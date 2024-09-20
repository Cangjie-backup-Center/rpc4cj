/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

package rpc4cj.transport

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
public class LoopyWriter {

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
            draining!: Bool = false,
            ssGoAwayHandler!: Option<(GoAway) -> (Bool, GrpcError)> = None){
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
        this.ssGoAwayHandler = ssGoAwayHandler
    }

    public static func newLoopyWriter(side: Int64, fr: Framer, cbuf: ControlBuffer, bdpEst: BdpEstimator): LoopyWriter {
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
    public func run(): GrpcError {
        var err: GrpcError = NULL_ERR
        while(true) {
            let (it, errGet): (CbItem, GrpcError) = this.cbuf.get(true)//Only true will loop
            err = this.runFirst(it, errGet)
            if (!err.isNull()) {
                return err
            }
            var gosched: Bool = true
            while(true) {
                let (itGet, errGetFalse): (CbItem, GrpcError) = this.cbuf.get(false)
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

    private func runFirst(it: CbItem, errGet: GrpcError): GrpcError {
        if (!errGet.isNull()) {
            this.cbuf.isClosed = true
            return errGet
        }
        let err: GrpcError = this.handle(it)
        if (!err.isNull()) {
            this.cbuf.isClosed = true
            return err
        }
        let (_, errPD): (Bool, GrpcError) = this.processData()
        if (!errPD.isNull()) {
            this.cbuf.isClosed = true
            return errPD
        }
        return NULL_ERR
    }

    private func runItGet(itGet: CbItem): Bool {
        var flagItNone: Bool = false
        if(itGet is DefaultCbItem) {
            flagItNone = true
        }
        return flagItNone
    }

    private func runFlagItNone(itGet: CbItem): GrpcError {
        let err: GrpcError = this.handle(itGet)
        if (!err.isNull()) {
            this.cbuf.isClosed = true
            return err
        }
        let (_, errp): (Bool, GrpcError) = this.processData()
        if (!errp.isNull()) {
            this.cbuf.isClosed = true
            return errp
        }
        return NULL_ERR
    }
    
    public func handle(any: CbItem): GrpcError {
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
            return this.incomingGoAwayHandler()
        } else if (any is DataFrameCbItem) {
            return this.preprocessData((any as DataFrameCbItem).getOrThrow())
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
            var str: OutStream = this.estdStreams[w.streamID]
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
        let (_, err): (Array<UInt8>, GrpcError) = this.framer.writeWindowUpdate(w.streamID, w.increment)
        return err
    }

    func incomingSettingsHandler(s: IncomingSettings): GrpcError {
        this.applySettings(s.ss)
        let (_, errWsa): (Array<UInt8>, GrpcError) = this.framer.writeSettingsAck()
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
        let (_, err): (Array<UInt8>, GrpcError) = this.framer.writeSettings(s.ss)
        return err
    }

    func headerHandler(h: HeaderFrame): GrpcError {
        if (this.side == serverSide) {
            if (!this.estdStreams.contains(h.streamID)) {
                return NULL_ERR
            }
            let str: OutStream = this.estdStreams[h.streamID]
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
        var hdr: HeaderFrame = (str.itl.dequeue() as HeaderFrame).getOrThrow()
        var err: GrpcError = hdr.initStream(str.id)
        if (!err.isNull()) {
            match(err as ConnectionError) {
                case Some(v) =>
                    if(v.desc.contains("ConnectionError") && v.temp) {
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
            let (_, err): (Array<UInt8>, GrpcError) = this.framer.writeRSTStream(c.streamID, c.rstCode)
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
            let (_, errRST): (Array<UInt8>, GrpcError) = this.framer.writeRSTStream(eas.streamID, ErrCodeNo)
            if (!errRST.isNull()) {
                return errRST
            }
        }
        return NULL_ERR
    }

    func incomingGoAwayHandler(): GrpcError {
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

    func preprocessData(df: DataFrameCbItem): GrpcError {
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
        let (_, err): (Array<UInt8>, GrpcError) = this.framer.writePing(p.ack, p.data)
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
            let buf: Array<Byte> = Array<Byte>(size, repeat: 0)
            let num: Int64 = this.hBuf.read(buf)
            if (num != size) {
                return GrpcError(GrpcUnknown, "read from this.hBuf fail!")
            }
            if (first) {
                first = false
                let (_, errWH): (Array<UInt8>, GrpcError) = this.framer.writeHeaders(streamID, buf, endStream, endHeaders, 0)
                err = errWH
            } else {
                let (_, errWH): (Array<UInt8>, GrpcError) = this.framer.writeContinuation(streamID, endHeaders, buf)
                err = errWH
            }
            if (!err.isNull()) {
                return err
            }
        }
        return NULL_ERR
    }

    
    func applySettings(ss: HashMap<Int64, UInt32>): GrpcError {
        for ((k, v) in ss) {
            if (k == SettingInitialWindowSize) {
                let num: UInt32 = this.oiws
                this.oiws = v
                if (num < this.oiws) {
                    for ((_, os) in this.estdStreams) {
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
        let dataItemOption: Option<DataFrameCbItem> = str.itl.peek() as DataFrameCbItem
        var dataItem: DataFrameCbItem = DataFrameCbItem()
        match(dataItemOption) {
            case Some(v) => dataItem = v
            case None => return (true, GrpcError(GrpcUnknown, "str.itl.peek() type is not GrpcDataFrame."))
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
    func processDataIf(str: OutStream, dataItem: DataFrameCbItem): (Bool, GrpcError) {
        var (_, err): (Array<UInt8>, GrpcError) = this.framer.writeData(dataItem.streamID, dataItem.endStream, EMPTY_ARRAY_UINT8)
        if (!err.isNull()) {
            return (false, err)
        }
        str.itl.dequeue()

        var trailer: Any = 0
        if (!str.itl.isEmpty()) {
            trailer = str.itl.peek()
        }

        if (str.itl.isEmpty()) {
            str.state = empty
        } else if (trailer is HeaderFrame) {
            let headerFrame: HeaderFrame = (trailer as HeaderFrame).getOrThrow()
            err = this.writeHeader(headerFrame.streamID, headerFrame.endStream, headerFrame.hf, headerFrame.onWrite)
            if (!err.isNull()) {
                return (false, err)
            }
            err = this.cleanupStreamHandler(headerFrame.cleanup)
            if (!err.isNull()) {
                return (false, NULL_ERR)
            }
        } else {
            this.activeStreams.enqueue(str)
        }
        return (true, NULL_ERR)
    }

    //the result is not return--notReturn.
    func processDataCentre(maxSize: Int64, str: OutStream, dataItem: DataFrameCbItem): (Bool, GrpcError) {
        var v1 = dataItem.h
        var v2 = dataItem.d
        var buf: Array<UInt8> = EMPTY_ARRAY_UINT8
        let hSize: Int64 = min(maxSize, dataItem.h.size)
        let dSize: Int64 = min(maxSize - hSize, dataItem.d.size)
        let size: Int64 = hSize + dSize
        if (hSize != 0) {
            if (dSize == 0) {
                buf = dataItem.h
            } else {
                var localBuf: Array<UInt8> = Array<UInt8>(size, repeat: 0)
                var v3 = dataItem.h.size
                try {
                v1.copyTo(localBuf, 0, 0, hSize)
                } catch (e: IndexOutOfBoundsException) {
                    throw IndexOutOfBoundsException("localBuf.size = ${localBuf.size},hSize = ${hSize},dataItem.h.size = ${dataItem.h.size},v3 = ${v3}")
                }
                try {
                v2.copyTo(localBuf, 0, hSize, dSize)
                } catch (e: IndexOutOfBoundsException) {
                    throw IndexOutOfBoundsException("localBuf.size = ${localBuf.size},hSize = ${hSize},dSize = ${dSize},dataItem.d.size = ${dataItem.d.size}")
                }
                buf = localBuf[0..size]
            }
        } else {
            buf = v2 //buf = dataItem.d
        }

        str.wq.replenish(size)
        var endStream: Bool = false
        if (dataItem.endStream && dataItem.h.size + dataItem.d.size <= size) {
            endStream = true
        }
        dataItem.onEachWrite()

        let (_, errWD): (Array<UInt8>, GrpcError) = this.framer.writeData(dataItem.streamID, endStream, buf[0..size])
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

        if (dataItem.h.size == 0 && dataItem.d.size == 0 && !str.itl.isEmpty()) {
            str.itl.dequeue()
        }
        return this.processDataEnd(str)
    }


    //the result is not return--notReturn.
    func processDataEnd(str: OutStream): (Bool, GrpcError) {
        let flagStrItlIsEmpty: Bool = str.itl.isEmpty()
        var trailer: Any = 0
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

let digits: String = "0123456789abcdefghijklmnopqrstuvwxyz"
let RUNESELF: UInt32  = 0x80
let NSMALLS: Int64 = 100
let SMALLS_STR: String = "00010203040506070809101112131415161718192021222324252627282930313233343536373839404142434445464748495051525354555657585960616263646566676869707172737475767778798081828384858687888990919293949596979899"
let SMALLS_STRING: Array<Rune> = SMALLS_STR.toRuneArray()
let a: Array<UInt8> = Array<UInt8>(64 + 1, repeat: 0) // +1 for sign of 64bit value in base 2


func itoa(nums: Int64): String {
    return formatInt(nums, 10)
}

// FormatInt returns the string representation of i in the given base,
// for 2 <= base <= 36. The result uses the lower-case letters 'a' to 'z'
// for digit values >= 10.
func formatInt(nums: Int64, base: Int64): String {
    if (0 <= nums && nums < NSMALLS && base == 10) {
        return small(nums)
    }
    return formatBits(UInt64(nums), base, nums < 0, false)
}

// small returns the string for an i with 0 <= i < nSmalls.
func small(nums: Int64): String {
    if (nums < 10) {
        return digits[nums..(nums+1)]
    }
    return SMALLS_STR[nums * 2 .. (nums * 2 + 2)]
}

func formatBits(nums: UInt64, base: Int64, neg: Bool, append_: Bool): String {
    if (base < 2 || base > digits.size) { throw Exception("strconv: illegal AppendInt/FormatInt base") }
    // 2 <= base && base <= digits.size()
    var index: Int64 = a.size
    var num: UInt64 = nums
    if (neg) {
        num = -num
    }
    if (base == 10) {
        var us: UInt64 = num
        while (us >= 100) {
            let isu: Int64 = Int64(us % 100 * 2)
            us /= 100
            index -= 2
            a[index + 1] = UInt8(UInt32(SMALLS_STRING[isu + 1]))
            a[index] = UInt8(UInt32(SMALLS_STRING[isu]))
        }

        // us < 100
        let ius: Int64 = Int64(us * 2)
        index--
        a[index] = UInt8(UInt32(SMALLS_STRING[ius + 1]))
        if (us >= 10) {
            index--
            a[index] = UInt8(UInt32(SMALLS_STRING[ius]))
        }
    }
    // add sign, if any
    if (neg) {
        index--
        a[index] = UInt8(UInt32(r'-'))
    }
    if (append_) {
        return ""
    }
    return String.fromUtf8(a[index .. a.size])
}
