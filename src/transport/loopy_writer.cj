
package transport

func defaultGoAwayToBoolAndGrpcError(ga: GoAway): (Bool, GrpcError) {
    return (false, NULL_ERR)
}

/*
 * Receive frames from the control buffer.
 * Each frame is processed separately; Most of the work done by loop is used to process data frames.
 * Loop maintains the queue of active streams, and each stream maintains the queue of data frames;
 * When the loop receives a data frame, it is added to the queue of the related flow.
 * Loop traverses the list of activity flows by processing one node per iteration,
 * so as to tightly reselect the circular scheduling of all flows.
 * When processing a stream, loop will write data bytes from the stream, with the minimum value of http2MaxFrameLen,
 * connection level flow control, and flow level flow control as the upper limit.
 */
class LoopyWriter {

    protected var side: Int64 = 0
    protected var cbuf: ControlBuffer = ControlBuffer()
    protected var sendQuota: UInt32 = 0
    protected var oiws: UInt32 = 0

    /*
     * Is a mapping of all established flows that have not been cleaned up.
     * On the client side, this is all the streams of the sending header.
     * On the server side, this is all the streams that receive the header.
     */
    protected var estdStreams: HashMap<UInt32, OutStream> = HashMap<UInt32, OutStream>() // Established streams.

    /*
     * Is a linked list of all flows, including the data to be sent and some flow level flow control quotas.
     * Within each flow, there is a list of data items to be sent (and possibly a trailer on the server side).
     */
    protected var activeStreams: OutStreamList = OutStreamList.newOutStreamList()

    protected var framer: Framer

    protected var hBuf: ByteArrayStream = ByteArrayStream()
    protected var hEnc: Encoder = Encoder.newEncoder()

    protected var bdpEst: BdpEstimator = BdpEstimator()
    protected var draining: Bool = false

    protected var ssGoAwayHandler: Option<(GoAway) -> (Bool, GrpcError)> = None

    public init(side!: Int64 = 0,
            cbuf!: ControlBuffer = ControlBuffer(),
            sendQuota!: UInt32 = 0,
            oiws!: UInt32 = 0,
            estdStreams!: HashMap<UInt32, OutStream> = HashMap<UInt32, OutStream>(),
            activeStreams!: OutStreamList = OutStreamList.newOutStreamList(),
            framer!: Framer,
            hBuf!: ByteArrayStream = ByteArrayStream(),
            hEnc!: Encoder = Encoder.newEncoder(),
            bdpEst!: BdpEstimator = BdpEstimator(),
            draining!: Bool = false){
        this.side = side
        this.cbuf = cbuf
        this.sendQuota = sendQuota
        this.oiws = oiws
        this.estdStreams = estdStreams
        this.activeStreams = activeStreams
        this.framer = framer
        this.hBuf = hBuf
        this.hEnc = hEnc
        this.bdpEst = bdpEst
        this.draining = draining
    }

    static func newLoopyWriter(side: Int64, fr: Framer, cbuf: ControlBuffer, bdpEst: BdpEstimator): LoopyWriter {
        return LoopyWriter(
            side:          side,
            cbuf:          cbuf,
            sendQuota:     UInt32(defaultWindowSize),
            oiws:          UInt32(defaultWindowSize),
            framer:        fr,
            bdpEst:        bdpEst
        )
    }

    /*
     * The operation should be run in a separate goroutine.
     * It reads control frames from controlBuf and processes them in the following ways:
     * 1. Update the internal status of the loop, or/and
     * 2. Write HTTP2 frame on the wire.
     *
     * Loop saves all the activity flows containing the data to be sent in the link list.
     * All streams in the activeStreams link list must have:
     * 1. Data to be sent, and
     * 2. Flow level flow control quota is available.
     *
     * In each iteration of the running loop, in addition to processing the incoming control frame,
     * loop calls processData, which processes a node in the activeStreams link list.
     * This causes HTTP2 frames to be written to the underlying write buffer.
     * When no more control frames can be read from controlBuf, loop will flush the write buffer.
     * As an optimization, to increase the batch size of each refresh,
     * if the batch size is too low and the stream goroutine has a chance to fill, the loop will generate a processor.
     */
    func run(): GrpcError {
        var err: GrpcError = NULL_ERR
        while(true) {
            let (it, errGet): (Any, GrpcError) = this.cbuf.get(true)//Only true will loop
            err = this.runFirst(it, errGet)
            if (!err.isNull()) {
                return err
            }
            var gosched: Bool = true
            while(true) {
                let (itGet, errGetFalse): (Any, GrpcError) = this.cbuf.get(false)
                if (!errGetFalse.isNull()) {
                    this.cbuf.isClosed = true
                    return errGetFalse
                }
                var flagItNone: Bool = this.runItGet(itGet)
                if (!flagItNone) {
                    err = this.runFlagItNone(itGet)
                    if (!err.isNull()) {
                        return err
                    }
                    continue
                }
                let (isEmptyFlag, errd): (Bool, GrpcError) = this.processData()
                if (!errd.isNull()) {
                    this.cbuf.isClosed = true
                    return errd
                }
                if (!isEmptyFlag) {
                    continue
                }
                if (gosched) {
                    gosched = false
                    if (this.framer.writer.offset < minBatchSize) {
                        continue
                    }
                }
                this.framer.writer.flush()
                break
            }
        }
        return NULL_ERR
    }

    private func runFirst(it: Any, errGet: GrpcError): GrpcError {
        if (!errGet.isNull()) {
            this.cbuf.isClosed = true
            return errGet
        }
        let err: GrpcError = this.handle(it)
        if (!err.isNull()) {
            this.cbuf.isClosed = true
            return err
        }
        let (flag, errPD): (Bool, GrpcError) = this.processData()
        if (!errPD.isNull()) {
            this.cbuf.isClosed = true
            return errPD
        }
        return NULL_ERR
    }

    private func runItGet(itGet: Any): Bool {
        var flagItNone: Bool = false
        if(itGet is Option<Int64>) {
            match((itGet as Option<Int64>).getOrThrow()){
                case Some(v) => ()
                case None => flagItNone = true
            }
        }
        return flagItNone
    }

    private func runFlagItNone(itGet: Any): GrpcError {
        let err: GrpcError = this.handle(itGet)
        if (!err.isNull()) {
            this.cbuf.isClosed = true
            return err
        }
        let (flagPD, errp): (Bool, GrpcError) = this.processData()
        if (!errp.isNull()) {
            this.cbuf.isClosed = true
            return errp
        }
        return NULL_ERR
    }
    
    func handle(any: Any): GrpcError {
        if (any is IncomingWindowUpdate) {
            return this.incomingWindowUpdateHandler((any as IncomingWindowUpdate).getOrThrow())
        } else if (any is OutgoingWindowUpdate) {
            return this.outgoingWindowUpdateHandler((any as OutgoingWindowUpdate).getOrThrow())
        } else if (any is IncomingSettings) {
            return this.incomingSettingsHandler((any as IncomingSettings).getOrThrow())
        } else if (any is OutgoingSettings) {
            return this.outgoingSettingsHandler((any as OutgoingSettings).getOrThrow())
        } else if (any is HeaderFrame) {
            return this.headerHandler((any as HeaderFrame).getOrThrow())
        } else if (any is RegisterStream) {
            return this.registerStreamHandler((any as RegisterStream).getOrThrow())
        } else if (any is CleanupStream) {
            return this.cleanupStreamHandler((any as CleanupStream).getOrThrow())
        } else if (any is EarlyAbortStream) {
            return this.earlyAbortStreamHandler((any as EarlyAbortStream).getOrThrow())
        } else if (any is IncomingGoAway) {
            return this.incomingGoAwayHandler((any as IncomingGoAway).getOrThrow())
        } else if (any is DataFrame) {
            return this.preprocessData((any as DataFrame).getOrThrow())
        } else if (any is Ping) {
            return this.pingHandler((any as Ping).getOrThrow())
        } else if (any is GoAway) {
            return this.goAwayHandler((any as GoAway).getOrThrow())
        } else {
            return GrpcError(GrpcUnknown, "transport: unknown control message type ")
        }
    }
    
    func incomingWindowUpdateHandler(w: IncomingWindowUpdate): GrpcError {
        if (w.streamID == 0) {
            this.sendQuota += w.increment
            return NULL_ERR
        }
        if (this.estdStreams.contains(w.streamID)) {
            var str: OutStream= this.estdStreams[w.streamID]
            str.bytesOutStanding -= Int64(w.increment)
            let strQuota: Int64 = Int64(this.oiws) - str.bytesOutStanding
            if (strQuota > 0 && str.state == waitingOnStreamQuota) {
                str.state = active
                this.activeStreams.enqueue(str)
                return NULL_ERR
            }
        }
        return NULL_ERR
    }

    func outgoingWindowUpdateHandler(w: OutgoingWindowUpdate): GrpcError {
        let (arr, err): (Array<UInt8>, GrpcError) = this.framer.writeWindowUpdate(w.streamID, w.increment)
        return err
    }

    func incomingSettingsHandler(s: IncomingSettings): GrpcError {
        let err: GrpcError = this.applySettings(s.ss)
        if (!err.isNull()) {
            return err
        }
        let (arr, errWsa): (Array<UInt8>, GrpcError) = this.framer.writeSettingsAck()
        return errWsa
    }

    func registerStreamHandler(h: RegisterStream): GrpcError {
        let str: OutStream = OutStream(
            id:    h.streamID,
            state: empty,
            wq:    h.wq
        )
        this.estdStreams.put(h.streamID, str)
        return NULL_ERR
    }

    func outgoingSettingsHandler(s: OutgoingSettings): GrpcError {
        let (arr, err): (Array<UInt8>, GrpcError) = this.framer.writeSettings(s.ss)
        return err
    }

    func headerHandler(h: HeaderFrame): GrpcError {
        if (this.side == serverSide) {
            let str: OutStream = this.estdStreams[h.streamID]
            if (!this.estdStreams.contains(h.streamID)) {
                return NULL_ERR
            }
            if (!h.endStream) {
                return this.writeHeader(h.streamID, h.endStream, h.hf, h.onWrite)
            }
            if (str.state != empty) {
                str.itl.enqueue(h)
                return NULL_ERR
            }
            let err: GrpcError = this.writeHeader(h.streamID, h.endStream, h.hf, h.onWrite)
            if (!err.isNull()) {
                return err
            }

            return this.cleanupStreamHandler(h.cleanup)
        }
        let str: OutStream = OutStream(
            id:    h.streamID,
            state: empty,
            wq:    h.wq
        )
        str.itl.enqueue(h)
        return this.originateStream(str)
    }

    func originateStream(str: OutStream): GrpcError {
        var hdr: HeaderFrame = HeaderFrame()
        match(str.itl.dequeue() as HeaderFrame){
            case Some(v) => hdr = v
            case None => return GrpcError(GrpcUnknown, "str.itl.dequeue() is not HeaderFrame.")
        }
        var err: GrpcError = hdr.initStream(str.id)
        if (!err.isNull()) {
            match(err as ConnectionError) {
                case Some(v) =>
                    if(v.desc.equals("ConnectionError") && v.temp) {
                        return err
                    }
                    return NULL_ERR
                case None => return NULL_ERR
            }
        }
        err = this.writeHeader(str.id, hdr.endStream, hdr.hf, hdr.onWrite)
        if (!err.isNull()){
            return err
        }
        this.estdStreams.put(str.id, str)
        return NULL_ERR
    }

    func cleanupStreamHandler(c: CleanupStream): GrpcError {
        c.onWrite()
        var str: OutStream = EMPTY_OUTSTREAM
        if (this.estdStreams.contains(c.streamID)) {
            str = this.estdStreams[c.streamID]
            this.estdStreams.remove(c.streamID)
            str.deleteSelf()
        }
        if (c.rst) {
            let (arr, err): (Array<UInt8>, GrpcError) = this.framer.writeRSTStream(c.streamID, c.rstCode)
            if (!err.isNull()) {
                return err
            }
        }
        if (this.side == clientSide && this.draining && this.estdStreams.size == 0) {
            return ErrConnClosing
        }
        return NULL_ERR
    }

    func earlyAbortStreamHandler(eas: EarlyAbortStream): GrpcError {
        if (this.side == clientSide) {
            return GrpcError(GrpcUnknown, "earlyAbortStream not handled on client")
        }

        if (eas.httpStatus == 0) {
            eas.httpStatus = 200
        }
        let headerFields: Array<HeaderField> = [
            HeaderField(":status", itoa(Int64(eas.httpStatus))),
            HeaderField("content-type", contentType(eas.contentSubtype)),
            HeaderField("grpc-status", itoa(Int64(eas.status.code))),
            HeaderField("grpc-message", encodeGrpcMessage(eas.status.msg))
        ]

        var err: GrpcError = this.writeHeader(eas.streamID, true, headerFields, defaultUnitToUnit, hasOnWrite: false)
        if (!err.isNull()) {
            return err
        }
        if (eas.rst) {
            let (arr, errRST): (Array<UInt8>, GrpcError) = this.framer.writeRSTStream(eas.streamID, ErrCodeNo)
            if (!errRST.isNull()) {
                return errRST
            }
        }
        return NULL_ERR
    }

    func incomingGoAwayHandler(ig: IncomingGoAway): GrpcError {
        if (this.side == clientSide) {
            this.draining = true
            if (this.estdStreams.size == 0) {
                return ErrConnClosing
            }
        }
        return NULL_ERR
    }

    func goAwayHandler(g: GoAway): GrpcError {
        match(this.ssGoAwayHandler) {
            case Some(f) =>
                let (drainingGah, err): (Bool, GrpcError) = f(g)
                if (!err.isNull()) {
                    return err
                }
                this.draining = drainingGah
            case None => ()
        }
        return NULL_ERR
    }

    func preprocessData(df: DataFrame): GrpcError {
        if (!this.estdStreams.contains(df.streamID)) {
            return NULL_ERR
        }
        let str: OutStream= this.estdStreams[df.streamID]
        str.itl.enqueue(df)
        if (str.state == empty) {
            str.state = active
            this.activeStreams.enqueue(str)
        }
        return NULL_ERR
    }

    func pingHandler(p: Ping): GrpcError {
        if (!p.ack) {
            this.bdpEst.timesnap(p.data)
        }
        let (arr, err): (Array<UInt8>, GrpcError) = this.framer.writePing(p.ack, p.data)
        return err
    }

    func writeHeader(streamID: UInt32, endStream: Bool, hf: Array<HeaderField>,
                    onWrite: () -> Unit, hasOnWrite!: Bool = true): GrpcError {
        if (hasOnWrite) {
            onWrite()
        }
        this.hBuf.clear()
        var err: GrpcError = NULL_ERR
        try {
            let arrEncode: Array<UInt8> = this.hEnc.encode(ArrayList<HeaderField>(hf))
            this.hBuf.write(arrEncode)
        } catch (e: Exception) {
            err = GrpcError(GrpcUnknown, e.toString())
        }

        var endHeaders: Bool = false
        var first: Bool = true
        while (!endHeaders) {
            var size: Int64 = this.hBuf.length
            if (size > http2MaxFrameLen) {
                size = http2MaxFrameLen
            } else {
                endHeaders = true
            }
            let buf: Array<Byte> = Array<Byte>(size, item: 0)
            let num: Int64 = this.hBuf.read(buf)
            if (num != size) {
                return GrpcError(GrpcUnknown, "read from this.hBuf fail!")
            }
            if (first) {
                first = false
                let (buffer, errWH): (Array<UInt8>, GrpcError) = this.framer.writeHeaders(streamID, buf, endStream, endHeaders, 0)
                err = errWH
            } else {
                let (buffer, errWH): (Array<UInt8>, GrpcError) = this.framer.writeContinuation(streamID, endHeaders, buf)
                err = errWH
            }
            if (!err.isNull()) {
                return err
            }
        }
        return NULL_ERR
    }

    
    func applySettings(ss: HashMap<Int64, Int32>): GrpcError {
        for ((k, v) in ss) {
            if (k == Int64(settingInitialWindowSize)) {
                let num: UInt32 = this.oiws
                this.oiws = UInt32(v)
                if (num < this.oiws) {
                    for ((kk, os) in this.estdStreams) {
                        if (os.state == waitingOnStreamQuota) {
                            os.state = active
                            this.activeStreams.enqueue(os)
                        }
                    }
                }
            }
        }
        return NULL_ERR
    }

    /*
     * Delete the first flow from the activity flow, write out up to 16KB of data,
     * and then put it at the end of the activity flow if there is more data to send and the flow has some flow level flow control.
     */
    func processData(): (Bool, GrpcError) {
        if (this.sendQuota == 0) {
            return (true, NULL_ERR)
        }
        let str: OutStream = this.activeStreams.dequeue()
        if (str.isNull() || str.itl.isEmpty()) {
            return (true, NULL_ERR)
        }
        let dataItemOption: Option<DataFrame> = str.itl.peek() as DataFrame
        var dataItem: DataFrame = DataFrame()
        match(dataItemOption) {
            case Some(v) => dataItem = v
            case None => return (true, GrpcError(GrpcUnknown, "str.itl.peek() type is not DataFrame."))
        }
        if (dataItem.h.size == 0 && dataItem.d.size == 0) {
            let (notReturn, errEnd): (Bool, GrpcError) = this.processDataIf(str, dataItem)
            if (!notReturn) {
                return (notReturn, errEnd)
            }
            return (false, NULL_ERR)
        }

        var maxSize: Int64 = http2MaxFrameLen
        let strQuota: Int64 = Int64(this.oiws) - str.bytesOutStanding
        if (strQuota <= 0) {
            str.state = waitingOnStreamQuota
            return (false, NULL_ERR)
        } else if (maxSize > strQuota) {
            maxSize = strQuota
        }
        if (maxSize > Int64(this.sendQuota)) {
            maxSize = Int64(this.sendQuota)
        }

        let (notReturn, errEnd): (Bool, GrpcError) = this.processDataCentre(maxSize, str, dataItem)
        if (!notReturn) {
            return (notReturn, errEnd)
        }
        return (false, NULL_ERR)
    }

    //the result is not return--notReturn.
    func processDataIf(str: OutStream, dataItem: DataFrame): (Bool, GrpcError) {
        var (arr, err): (Array<UInt8>, GrpcError) = this.framer.writeData(dataItem.streamID, dataItem.endStream, EMPTY_ARRAY_UINT8)
        if (!err.isNull()) {
            return (false, err)
        }
        str.itl.dequeue()

        let trailer = str.itl.peek()
        if (str.itl.isEmpty()) {
            str.state = empty
        } else if (trailer is HeaderFrame) {
            match(trailer as HeaderFrame) {
                case Some(v) =>
                    err = this.writeHeader(v.streamID, v.endStream, v.hf, v.onWrite)
                    if (!err.isNull()) {
                        return (false, err)
                    }
                    err = this.cleanupStreamHandler(v.cleanup)
                    if (!err.isNull()) {
                        return (false, NULL_ERR)
                    }
                case None => ()
            }
        } else {
            this.activeStreams.enqueue(str)
        }
        return (true, NULL_ERR)
    }

    //the result is not return--notReturn.
    func processDataCentre(maxSize: Int64, str: OutStream, dataItem: DataFrame): (Bool, GrpcError) {
        var buf: Array<UInt8> = EMPTY_ARRAY_UINT8
        let hSize: Int64 = min(maxSize, dataItem.h.size)
        let dSize: Int64 = min(maxSize - hSize, dataItem.d.size)
        let size: Int64 = hSize + dSize
        if (hSize != 0) {
            if (dSize == 0) {
                buf = dataItem.h
            } else {
                var localBuf: Array<UInt8> = Array<UInt8>(size, item: 0)
                dataItem.h.copyTo(localBuf, 0, 0, hSize)

                dataItem.d.copyTo(localBuf, 0, hSize, dSize)
                buf = localBuf[0..size]
            }
        } else {
            buf = dataItem.d
        }

        str.wq.replenish(size)
        var endStream: Bool = false
        if (dataItem.endStream && dataItem.h.size + dataItem.d.size <= size) {
            endStream = true
        }
        dataItem.onEachWrite()

        let (arr, errWD): (Array<UInt8>, GrpcError) = this.framer.writeData(dataItem.streamID, endStream, buf[0..size])
        if (!errWD.isNull()) {
            return (false, errWD)
        }
        str.bytesOutStanding += size
        this.sendQuota -= UInt32(size)

        if (hSize >= dataItem.h.size) {
            dataItem.h = EMPTY_ARRAY_UINT8
        } else {
            dataItem.h = dataItem.h[hSize..dataItem.h.size]
        }

        if (dSize >= dataItem.d.size) {
            dataItem.d = EMPTY_ARRAY_UINT8
        } else {
            dataItem.d = dataItem.d[dSize..dataItem.d.size]
        }

        if (dataItem.h.size == 0 && dataItem.d.size == 0) {
            str.itl.dequeue()
        }
        return this.processDataEnd(str)
    }


    //the result is not return--notReturn.
    func processDataEnd(str: OutStream): (Bool, GrpcError) {
        let flagStrItlIsEmpty: Bool = str.itl.isEmpty()
        var trailer: Any = EMPTY_OUTSTREAM
        if(!flagStrItlIsEmpty) {
            trailer = str.itl.peek()
        }
        if (str.itl.isEmpty()) {
            str.state = empty
        } else if (trailer is HeaderFrame) {
            match(trailer as HeaderFrame) {
                case Some(v) =>
                    var err: GrpcError = this.writeHeader(v.streamID, v.endStream, v.hf, v.onWrite)
                    if (!err.isNull()) {
                        return (false, err)
                    }
                    err = this.cleanupStreamHandler(v.cleanup)
                    if (!err.isNull()) {
                        return (false, NULL_ERR)
                    }
                case None => ()
            }
        } else if (Int64(this.oiws) - str.bytesOutStanding <= 0) {
            str.state = waitingOnStreamQuota
        } else {
            this.activeStreams.enqueue(str)
        }
        return (true, NULL_ERR)
    }
}
