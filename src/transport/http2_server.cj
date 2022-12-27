package transport

//headerFields length
let HEADER_FIELDS_NUM_START: Int64 = 2
let HEADER_FIELDS_NUM: Int64 = 4

//Use HTTP2 to implement the ServerTransport interface.
public class Http2Server <: ServerTransport {

    //Keep this field 64 bit aligned. Accessed atomically.
    protected var lastRead: Int64 = 0

    protected var conn: GRPCConnSocket

    var loopy: LoopyWriter

    protected var remoteAddr: SocketAddress = EMPTY_ADDR
    protected var localAddr: SocketAddress = EMPTY_ADDR

    //Authentication information about the connection
    protected var authInfo: Option<AuthInfo> = None
    protected var inTapHandle: ServerInHandle = ServerInHandle()

    var framer: Framer

    //The maximum number of concurrent streams.
    protected var maxStreams: UInt32 = 0

    //All control related tasks, such as window updates, reset flows, and various settings, are delivered to the controller.
    var controlBuf: ControlBuffer = ControlBuffer()
    var fc: TrInFlow = TrInFlow()

    protected var stats: Array<GrpcHandler> = Array<GrpcHandler>()
    //Keepalive and max age parameters of the server.
    protected var kp: ServerParameters = ServerParameters()
    //Maintain the effectiveness of the execution strategy.
    protected var kep: EnforcementPolicy = EnforcementPolicy()

    //The time when the instance was last pinged.
    protected var lastPingAt: Time = Time.now()
    //So far, the number of times the client violated the keepalive ping policy.
    protected var pingStrikes: UInt8 = 0

    /*
     * Flag indicating that the ping hits should be reset to 0.
     * This option is set whenever data or header frames are sent. 1 means yes.
     */
    protected var resetPingStrikes: UInt32 = 0
    protected var initialWindowSize: Int32 = 0

    //Broadband related
    var bdpEst: BdpEstimator = BdpEstimator()

    protected var maxSendHeaderListSize: UInt32 = 0
    protected let mu: ReentrantMutex = ReentrantMutex()
    protected var state: Int64 = 0
    protected var activeStreams: HashMap<UInt32, Stream> = HashMap<UInt32, Stream>()

    /*
     * The time when the connection is idle.
     * This may be the beginning of the connection, or when the number of RPCs drops to 0.
     * This value is set to 0 when the connection is busy.
     */
    protected var idle: Time = Time.now()

    var czData: ChannelzData = ChannelzData()

    protected var maxStreamMu: ReentrantMutex = ReentrantMutex()
    //Max stream ID seen
    protected var maxStreamID: UInt32 = 0

    public var idleTimeout: Duration = EMPTY_TIME

    init(lastRead!: Int64 = 0,
        conn!: GRPCConnSocket,
        remoteAddr!: SocketAddress = EMPTY_ADDR,
        localAddr!: SocketAddress = EMPTY_ADDR,
        authInfo!: Option<AuthInfo> = None,
        inTapHandle!: ServerInHandle = ServerInHandle(),
        framer!: Framer, loopy!: LoopyWriter,
        maxStreams!: UInt32 = 0,
        controlBuf!: ControlBuffer = ControlBuffer(),
        fc!: TrInFlow = TrInFlow(),
        stats!: Array<GrpcHandler> = Array<GrpcHandler>(),
        kp!: ServerParameters = ServerParameters(),
        kep!: EnforcementPolicy = EnforcementPolicy(),
        lastPingAt!: Time = Time.now(), pingStrikes!: UInt8 = 0,
        resetPingStrikes!: UInt32 = 0,
        initialWindowSize!: Int32 = 0,
        maxSendHeaderListSize!: UInt32 = 0, state!: Int64 = 0,
        activeStreams!: HashMap<UInt32, Stream> = HashMap<UInt32, Stream>(),
        idle!: Time = Time.now(),
        czData!: ChannelzData = ChannelzData(),
        maxStreamID!: UInt32 = 0,
        idleTimeout!: Duration = EMPTY_TIME
    ) {
        this.lastRead = lastRead
        this.conn = conn
        this.remoteAddr = remoteAddr
        this.localAddr = localAddr
        this.authInfo = authInfo
        this.inTapHandle = inTapHandle
        this.framer = framer
        this.loopy = LoopyWriter(framer: framer)
        this.maxStreams = maxStreams
        this.controlBuf = controlBuf
        this.fc = fc
        this.stats = stats
        this.kp = kp
        this.kep = kep
        this.lastPingAt = lastPingAt
        this.pingStrikes = pingStrikes
        this.resetPingStrikes = resetPingStrikes
        this.initialWindowSize = initialWindowSize
        this.maxSendHeaderListSize = maxSendHeaderListSize
        this.state = state
        this.activeStreams = activeStreams
        this.idle = idle
        this.czData = czData
        this.maxStreamID = maxStreamID
        this.idleTimeout = idleTimeout
    }

    /*
     * Create an http2 transport using the conn and configuration options in the configuration.
     * If successful, non-zero transmission and zero error are returned. 
     * On failure, it returns a nil transfer and a non nil error.
     * For a special case, the underlying conn is closed before reading the client foreword, and it returns a nil transfer and a NIR error.
     */
    public static func newServerTransport(conn: GRPCConnSocket, config: ServerConfig): (Option<ServerTransport>, GrpcError) {
        let (framer, loopy, t, errS): (Framer, LoopyWriter, Http2Server, GrpcError) = newServerTransportStart(conn, config)
        if (!errS.isNull()) {
            return (None, errS)
        }

        var err: GrpcError = NULL_ERR
        func errClose() {
            if (!err.isNull()) { t.close() }
        }
        var preface: Array<UInt8> = Array<UInt8>(clientPreface.size, item: 0)
        var num: Int64 = 0
        try {
            num = t.conn.read(preface)
        } catch (e: Exception) {
            err = GrpcError(GrpcUnknown, e.message)
        }
        if (!err.isNull()) {
            errClose()
            if (err is EOFError) {
                return (None, EOFError())
            }
            return (None, ConnectionError("transport: http2Server.HandleStreams failed to receive the preface from client: ${err.msg}", false, err))
        }
        if (preface != clientPreface) {
            errClose()
            return (None, ConnectionError("transport: http2Server.HandleStreams received bogus greeting from client: ${preface}", false, NULL_ERR))
        }
        let (frame, isMHFrame, errRF): (Frame, Bool, GrpcError) = t.framer.readFrame()
        if (errRF is EOFError || errRF is ErrUnexpectedEOF) {
            errClose()
            return (None, err)
        }
        err = errRF
        if (!err.isNull()) {
            errClose()
            return (None, ConnectionError("transport: http2Server.HandleStreams failed to read initial settings frame: ${err.msg}", false, err))
        }
        t.lastRead = unixNano()
        if (frame.types != FREAM_SETTINGS) {
            errClose()
            return (None, ConnectionError("transport: http2Server.HandleStreams saw invalid preface type ${frame.types} from client", false, NULL_ERR))
        }

        newServerTransportEnd(t, (frame as GrpcSettingsFrame).getOrThrow())
        errClose()
        return (Option<ServerTransport>.Some(t), NULL_ERR)
    }

    private static func newServerTransportEnd(h2Server: Http2Server, frame: GrpcSettingsFrame): Unit {
        h2Server.handleSettings(frame)
        spawn { =>
            h2Server.loopy = LoopyWriter.newLoopyWriter(serverSide, h2Server.framer, h2Server.controlBuf, h2Server.bdpEst)
            h2Server.loopy.ssGoAwayHandler = h2Server.outgoingGoAwayHandler
            h2Server.loopy.run()
            h2Server.conn.close()
            h2Server.controlBuf.finish()
        }
    }

    private static func newServerTransportStart(conn: GRPCConnSocket, config: ServerConfig):
                                        (Framer, LoopyWriter, Http2Server, GrpcError) {
        var authInfo: AuthInfo = Info(CommonAuthInfo())
        let writeBufSize: Int64 = config.writeBufferSize
        var maxHeaderListSize: Int64 = defaultServerMaxHeaderListSize
        if (config.maxHeaderListSize > 0) {
            maxHeaderListSize = Int64(config.maxHeaderListSize)
        }
        var framer: Framer = Framer(conn, writeBufSize)//有--1
        let loopy: LoopyWriter = LoopyWriter(framer: framer)//有--2
        var settings: HashMap<UInt16, UInt32> = HashMap<UInt16, UInt32>()
        settings.put(UInt16(SettingMaxFrameSize), UInt32(http2MaxFrameLen))
        var maxStreams: UInt32 = config.maxStreams
        if (maxStreams == 0) {
            maxStreams = UInt32.Max
        } else {
            settings.put(UInt16(SettingMaxConcurrentStreams), UInt32(maxStreams))
        }

        let (dynamicWindow, iwz, icwz): (Bool, Int32, Int32) = newServerTransportSettings(settings, config)

        let (arr, errWS): (Array<UInt8>, GrpcError) = framer.writeSettings(settings)

        if (!errWS.isNull()) {
            return(framer, loopy, Http2Server(conn: conn, framer: framer, loopy: loopy), ConnectionError("transport: ${errWS.msg}", false, errWS))
        }
        let delta: UInt32 = UInt32(icwz - defaultWindowSize)
        if (delta > 0) {
            let (arrwu, errwu): (Array<UInt8>, GrpcError) = framer.writeWindowUpdate(0, delta)
            if (!errwu.isNull()) {
                return(framer, loopy, Http2Server(conn: conn, framer: framer, loopy: loopy), ConnectionError("transport: ${errwu.msg}", false, errwu))
            }
        }

        let kp: ServerParameters = config.keepaliveParams
        newServerTransportHandleKp(kp)
        let kep: EnforcementPolicy = config.keepalivePolicy
        if (kep.minTime == EMPTY_TIME) {
            kep.minTime = defaultKeepalivePolicyMinTime
        }
        let h2Server: Http2Server = Http2Server(
            conn: conn, remoteAddr: conn.getRemoteAddr(), localAddr: conn.getLocalAddr(),
            authInfo: authInfo, framer: framer, loopy: loopy, maxStreams: maxStreams,
            inTapHandle: config.inTapHandle, fc: TrInFlow(UInt32(icwz)), state: reachable,
            stats: Array<GrpcHandler>(config.statsHandlers), kp: kp, idle: Time.now(), kep: kep, initialWindowSize: iwz
        )
        newServerTransportH2Server(h2Server, dynamicWindow)
        return(framer, loopy, h2Server, NULL_ERR)
    }

    private static func newServerTransportSettings(settings: HashMap<UInt16, UInt32>, config: ServerConfig): (Bool, Int32, Int32) {
        var iwz: Int32 = initialWindowSizeLen
        var dynamicWindow: Bool = true
        if (config.initialWindowSize >= defaultWindowSize) {
            iwz = config.initialWindowSize
            dynamicWindow = false
        }
        var icwz: Int32 = initialWindowSizeLen
        if (config.initialConnWindowSize >= defaultWindowSize) {
            icwz = config.initialConnWindowSize
            dynamicWindow = false
        }
        if (iwz != defaultWindowSize) {
            settings.put(UInt16(SettingInitialWindowSize), UInt32(iwz))
        }
        if (config.maxHeaderListSize != 0) {
            settings.put(UInt16(SettingInitialWindowSize), UInt32(config.maxHeaderListSize))
        }
        if (config.headerTableSize != 0) {
            settings.put(UInt16(SettingHeaderTableSize), UInt32(config.headerTableSize))
        }
        return (dynamicWindow, iwz, icwz)
    }

    private static func newServerTransportH2Server(t: Http2Server, dynamicWindow: Bool): Unit {
        t.controlBuf = ControlBuffer()
        if (dynamicWindow) {
            var bdpe: BdpEstimator = BdpEstimator(t.updateFlowControl)
            bdpe.bdp = UInt32(initialWindowSizeLen)
            t.bdpEst = bdpe
        }
        let num: Int64 = t.stats.size
        for (i in 0..num) {
            let sh: GrpcHandler = t.stats[i]
            sh.tagConn(ConnTagInfo(remoteAddr: t.remoteAddr, localAddr: t.localAddr))
            sh.handleConn(ConnBegin())
        }
        t.framer.writer.flush()
    }

    private static func newServerTransportHandleKp(kp: ServerParameters): Unit {
        if (kp.maxConnectionIdle == EMPTY_TIME) {
            kp.maxConnectionIdle = defaultMaxConnectionIdle
        }
        if (kp.maxConnectionAge == EMPTY_TIME) {
            kp.maxConnectionAge = defaultMaxConnectionAge
        }
        if (kp.maxConnectionAgeGrace == EMPTY_TIME) {
            kp.maxConnectionAgeGrace = defaultMaxConnectionAgeGrace
        }
        if (kp.time == EMPTY_TIME) {
            kp.time = defaultServerKeepaliveTime
        }
        if (kp.timeout == EMPTY_TIME) {
            kp.timeout = defaultServerKeepaliveTimeout
        }
    }

    func outgoingGoAwayHandler(g: GoAway): (Bool, GrpcError) {
        synchronized(this.maxStreamMu){
            synchronized(this.mu){
                if (this.state == closing) {
                    return (false, ErrConnClosing)
                }
                if (!g.headsUp) {
                    this.state = draining
                    var sid: UInt32 = this.maxStreamID
                    if (this.activeStreams.size == 0) {
                        g.closeConn = true
                    }
                    let (arr, err): (Array<UInt8>, GrpcError) = this.framer.writeGoAway(sid, g.code, g.debugData)
                    if (!err.isNull()) {
                        return (false, err)
                    }
                    if (g.closeConn) {
                        this.framer.writer.flush()
                        return (false, GrpcError(GrpcUnknown, "transport: Connection closing"))
                    }
                    return (true, NULL_ERR)
                }
            }
        }
        let (arr, err): (Array<UInt8>, GrpcError) = this.framer.writeGoAway(UInt32.Max, ErrCodeNo, EMPTY_ARRAY_UINT8)
        if (!err.isNull()) {
            return (false, err)
        }

        let (arrp, errp): (Array<UInt8>, GrpcError) = this.framer.writePing(false, goAwayPing.data)
        if (!errp.isNull()) {
            return (false, errp)
        }
        this.controlBuf.put(GoAway(code: g.code, debugData: g.debugData))
        return (false, NULL_ERR)
    }

    func updateFlowControl(n: UInt32): Unit {
        synchronized(this.mu){
            for ((k, s) in this.activeStreams) {
                s.fc.newLimit(n)
            }
            this.initialWindowSize = Int32(n)
        }
        this.controlBuf.put(OutgoingWindowUpdate(
            streamID:  0,
            increment: this.fc.newLimit(n)
        ))
        this.controlBuf.put(OutgoingSettings(
            ss: HashMap<UInt16, UInt32>([(UInt16(SettingInitialWindowSize), n)])
        ))

    }

    //Receives the incoming stream using the given handler.
    public func handleStreams(handle: (Stream) -> Unit, traceCtx: (String) -> Unit): Unit {
        while(true) {
            let (frame, isMHFrame, err): (Frame, Bool, GrpcError) = this.framer.readFrame()
            this.lastRead = unixNano()
            if (!err.isNull()) {
                if (err is StreamError) {
                    let se: StreamError = (err as StreamError).getOrThrow()
                    var stream: Stream
                    synchronized(this.mu){
                        stream = this.activeStreams[se.streamID]
                    }
                    if (!stream.isNull()) {
                        this.closeStream(stream, true, se.code, false)
                    } else {
                        let cleanupStream: CleanupStream = CleanupStream(
                            streamID: se.streamID,
                            rst:      true,
                            rstCode:  se.code
                        )
                        this.controlBuf.put(cleanupStream)
                    }
                    continue
                }
                if (err.msg.equals("EOF") || err.msg.equals("unexpected EOF")) {
                    this.close()
                    return
                }
                this.close()
                return
            }
            match (frame.types) {
                case 0x0 => this.handleData((frame as GrpcDataFrame).getOrThrow())
                case 0x3 =>
                    spawn { =>
                            this.handleRSTStream((frame as GrpcRSTStreamFrame).getOrThrow())
                    }
                case 0x4 =>
                    spawn { =>
                        this.handleSettings((frame as GrpcSettingsFrame).getOrThrow())
                    }
                case 0x6 =>
                    spawn { =>
                        this.handlePing((frame as GrpcPingFrame).getOrThrow())
                    }
                case 0x8 =>
                    spawn { =>
                        this.handleWindowUpdate((frame as GrpcWindowUpdateFrame).getOrThrow())
                    }
                case 0x7 => ()//GOAWAY
                case _ =>
                    if (isMHFrame) {
                        if (this.operateHeaders((frame as MetaHeadersFrame).getOrThrow(), handle, traceCtx)) {
                            this.close()
                            break
                        }
                    }
            }
        }
    }

    protected func getStream(frame: Frame): (Stream, Bool) {
        synchronized(this.mu) {
            if (!this.activeStreams.contains(frame.streamID)) {
                return (Stream(), false)
            }
            let stream: Stream = this.activeStreams[frame.streamID]
            return (stream, true)
        }
    }

    protected func handleData(frame: GrpcDataFrame): Unit {
        let size: UInt32 = frame.length
        var sendBDPPing: Bool = false
        if (!this.bdpEst.isNull()) {
            sendBDPPing = this.bdpEst.add(size)
        }

        let wnum: UInt32 = this.fc.onData(size)
        if (wnum > 0) {
            let owp: OutgoingWindowUpdate = OutgoingWindowUpdate(streamID: 0, increment: wnum)
            this.controlBuf.put(owp)
        }

        if (sendBDPPing) {
            let w: UInt32 = this.fc.reset()
            if (w > 0) {
                this.controlBuf.put(OutgoingWindowUpdate(
                    streamID:  0,
                    increment: w,
                ))
            }
            this.controlBuf.put(bdpPing)
        }

        let (s, ok): (Stream, Bool)= this.getStream(frame)
        if (!ok) { return }
        if (s.getState() == streamReadDone) {
            this.closeStream(s, true, ErrCodeStreamClosed, false)
            return
        }
        if (size > 0) {
            let err: GrpcError = s.fc.onData(size)
            if (!err.isNull()) {
                this.closeStream(s, true, ErrCodeFlowControl, false)
                return
            }
            if (hasPadded(frame.flags)) {
                let num: UInt32 = s.fc.onRead(size - frame.length)
                if (num > 0) {
                    let owp: OutgoingWindowUpdate = OutgoingWindowUpdate(streamID: s.id, increment: num)
                    this.controlBuf.put(owp)
                }
            }
            if (frame.length > 0) {
                let arr: Array<UInt8> = frame.payload
                if (arr.size > 0) {
                    s.write(arr)
                }
            }
        }
        if (streamEnded(frame.flags)) {
            s.compareAndSwapState(streamActive, streamReadDone)
            let rm: RecvMsg = RecvMsg(err: EOFError())
            s.write(rm)
        }
    }

    protected func handleRSTStream(frame: GrpcRSTStreamFrame): Unit {
        let (s, ok): (Stream, Bool)= this.getStream(frame)
        if (ok) {
            this.closeStream(s, false, 0, false)
            return
        }
        let cs: CleanupStream = CleanupStream(
            streamID: frame.streamID,
            rst:      false,
            rstCode:  0,
            onWrite:  defaultUnitToUnit
        )
        this.controlBuf.put(cs)
    }

    protected func handleSettings(frame: GrpcSettingsFrame): Unit {
        if (isAck(frame.flags)) {
            return
        }
        var ss: HashMap<Int64, UInt32> = HashMap<Int64, UInt32>()
        //like: [-1, 4194, -1, 0, -1 1048]
        let parameters: Array<UInt32> = frame.parameters
        let num: Int64 = parameters.size
        for (i in 0..num) {
            let val: UInt32 = parameters[i]
            if (val != 0) {
                ss.put(i, val)
            }
        }
        let incomingSettings: IncomingSettings = IncomingSettings(ss: ss)
        this.controlBuf.executeAndPut(defaultAnyToBool, incomingSettings, fIsNull: true)
    }

    func handlePing(frame: GrpcPingFrame): Unit {
        if (isAck(frame.flags)) {
            if (frame.payload == goAwayPing.data) {
                return
            }
            if (!this.bdpEst.isNull()) {
                this.bdpEst.calculate(frame.payload)
            }
            return
        }
        let pingAck: Ping = Ping(ack: true, data: frame.payload)
        this.controlBuf.put(pingAck)
        let now: Time = Time.now()
        if (this.resetPingStrikes == 1) {
            this.resetPingStrikes = 0
            this.pingStrikes = 0
            this.lastPingAt = now
            return
        }
        var ns: Int64 = 0
        synchronized(this.mu) {
            ns = this.activeStreams.size
        }
        if (ns < 1 && !this.kep.permitWithoutStream) {
            this.lastPingAt += defaultPingTimeout
            if (this.lastPingAt > now) {
                this.pingStrikes++
            }
        } else {
            this.lastPingAt += this.kep.minTime
            if (this.lastPingAt > now) {
                this.pingStrikes++
            }
        }

        if (Int64(this.pingStrikes) > maxPingStrikes) {
            let ga: GoAway = GoAway(
                code: ErrCodeEnhanceYourCalm,
                debugData: "too_many_pings".toUtf8Array(),
                closeConn: true
            )
            this.controlBuf.put(ga)
        }
        this.lastPingAt = now
    }

    func handleWindowUpdate(frame: GrpcWindowUpdateFrame): Unit {
        let inwp: IncomingWindowUpdate = IncomingWindowUpdate(
            streamID:  frame.streamID,
            increment: frame.increment
        )
        this.controlBuf.put(inwp)
    }

    //Performs operations on decoded headers.
    protected func operateHeaders(frame: MetaHeadersFrame, handle: (Stream) -> Unit, traceCtx: (String) -> Unit): Bool {
        synchronized(this.maxStreamMu){
            let streamID: UInt32 = frame.headersFrame.streamID
            if (frame.truncated) {
                let cs: CleanupStream = CleanupStream(
                    streamID: streamID,
                    rst:      true,
                    rstCode:  ErrCodeFrameSize,
                    onWrite:  defaultUnitToUnit
                )
                this.controlBuf.put(cs)
                return false
            }
            if (streamID % 2 != 1 || streamID <= this.maxStreamID) {
                return true
            }
            this.maxStreamID = streamID
            let s: Stream = Stream(
                id:  streamID,
                st:  this,
                fc:  InFlow(UInt32(this.initialWindowSize))
            )

            var mdata: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
            let (isGRPC, httpMethod, headerError, timeoutSet, timeout): (Bool, String, Bool, Bool, Duration) = this.operateHeadersFor(s, mdata, frame)

            let notReturn: Bool = this.operateHeadersCentre(httpMethod, headerError, timeoutSet, timeout, isGRPC, streamID, s, mdata, frame)
            if (!notReturn) {
                return notReturn
            }
            this.operateHeadersEnd(s, mdata, frame)

            handle(s)
            return false
        }
    }

    private func operateHeadersFor(s: Stream, mdata: HashMap<String, Array<String>>,
                                    frame: MetaHeadersFrame): (Bool, String, Bool, Bool, Duration) {
        var isGRPC: Bool = false
        var httpMethod: String = ""
        var headerError: Bool = false

        var timeoutSet: Bool = false
        var timeout: Duration = Duration.nanosecond()
        let fields: Array<HeaderField> = frame.fields
        let num: Int64 = fields.size
        for (i in 0..num) {
            let hf: HeaderField = fields[i]
            if (hf.name.equals("content-type")) {
                let (contentSubtype, validContentType): (String, Bool) = handleContentSubtype(hf.value)
                if (!validContentType) {
                    continue
                }
                appendHashMapValue(mdata, hf.name, hf.value)
                s.contentSubtype = contentSubtype
                isGRPC = true
            } else if (hf.name.equals("grpc-encoding")) {
                s.recvCompress = hf.value
            } else if (hf.name.equals(":method")) {
                httpMethod = hf.value
            } else if (hf.name.equals(":path")) {
                s.method = hf.value
            } else if (hf.name.equals("grpc-timeout")) {
                timeoutSet = true
                let (duration, err): (Duration, GrpcError) = decodeTimeout(hf.value)
                timeout = duration
                if (!err.isNull()) {
                    headerError = true
                }
            } else if (hf.name.equals("connection")) {
                headerError = true
            } else {
                if (isReservedHeader(hf.name) && !isWhitelistedHeader(hf.name)) {
                    continue
                }
                let (v, err): (String, GrpcError) = decodeMetadataHeader(hf.name, hf.value)
                if (!err.isNull()) {
                    headerError = true
                    continue
                }
                appendHashMapValue(mdata, hf.name, v)
            }
        }
        return (isGRPC, httpMethod, headerError, timeoutSet, timeout)
    }

    private func operateHeadersCentre(httpMethod: String, headerError: Bool, timeoutSet: Bool, timeout: Duration, isGRPC: Bool, streamID: UInt32, s: Stream,
                                    mdata: HashMap<String, Array<String>>, frame: MetaHeadersFrame): Bool {
        var authority: Array<String> = Array<String>()
        var host: Array<String> = Array<String>()
        var authorityLen: Int64 = 0
        var lenHost: Int64 = 0
        if (mdata.contains(":authority")) {
            authority = mdata[":authority"]
            authorityLen = authority.size
        }
        if (mdata.contains("host")) {
            host = mdata["host"]
            lenHost = host.size
        }
        if (authorityLen > 1 || lenHost > 1) {
            let errMsg: String = "num values of :authority: ${authorityLen}, num values of host: ${lenHost}, both must only have 1 value as per HTTP/2 spec"
            let es: EarlyAbortStream = EarlyAbortStream(
                httpStatus: 400, streamID: streamID, contentSubtype: s.contentSubtype,
                status: GrpcError(insideInternal, errMsg), rst: !streamEnded(frame.flags)
            )
            this.controlBuf.put(es)
            return false
        }
        if (!isGRPC || headerError) {
            let cs: CleanupStream = CleanupStream(streamID: streamID, rst: true, rstCode: ErrCodeProtocol, onWrite: defaultUnitToUnit)
            this.controlBuf.put(cs)
            return false
        }
        if (authorityLen == 0 && lenHost > 0) {
            mdata.put(":authority", host)
        } else {
            mdata.remove("host")
        }
        if (streamEnded(frame.flags)) {
            s.state = streamReadDone
        }
        if (timeoutSet) {
            this.idleTimeout = timeout
        }

        return this.operateHeadersMu(httpMethod, s, streamID, frame)
    }

    //the result is not return--notReturn.
    private func operateHeadersMu(httpMethod: String, s: Stream, streamID: UInt32, frame: MetaHeadersFrame): Bool {
        synchronized(this.mu) {
            if (this.state != reachable) {
                s.cancel
                return false
            }
            if (UInt32(this.activeStreams.size) >= this.maxStreams) {
                let cleanupStream: CleanupStream = CleanupStream(streamID: streamID, rst: true, rstCode: ErrCodeRefusedStream, onWrite: defaultUnitToUnit)
                this.controlBuf.put(cleanupStream)
                s.cancel
                return false
            }
            if (!httpMethod.equals("POST")) {
                let errMsg: String = "http2Server.operateHeaders parsed a :method field: ${httpMethod} which should be POST"
                let es: EarlyAbortStream = EarlyAbortStream(
                    httpStatus:     405,
                    streamID:       streamID,
                    contentSubtype: s.contentSubtype,
                    status:         GrpcError(insideInternal, errMsg),
                    rst:            !streamEnded(frame.flags)
                )
                this.controlBuf.put(es)
                s.cancel
                return false
            }
            if (!this.inTapHandle.isNull()) {
                let info: String = s.method
                var err: GrpcError = this.inTapHandle.f(info)
                if (!err.isNull()) {
                    let es: EarlyAbortStream = EarlyAbortStream(
                        httpStatus:     200,
                        streamID:       s.id,
                        contentSubtype: s.contentSubtype,
                        status:         err,
                        rst:            !streamEnded(frame.flags)
                    )
                    this.controlBuf.put(es)
                    return false
                }
            }
            this.activeStreams.put(streamID, s)
            if (this.activeStreams.size == 1) {
                //0001-01-01 00:00:00 +0000 UTC
                this.idle = TIME_UTC_ZONE
            }
            return true
        }
    }

    private func operateHeadersEnd(s: Stream, mdata: HashMap<String, Array<String>>, frame: MetaHeadersFrame): Unit {
        if (isOn()) {
            this.czData.streamsStarted++
            this.czData.lastStreamCreatedTime = unixNano()
        }
        let num: Int64 = this.stats.size
        for (i in 0..num) {
            let sh: GrpcHandler = this.stats[i]
            sh.tagRPC(RPCTagInfo(fullMethodName: s.method))
            let inHeader: InHeader = InHeader(
                fullMethod:  s.method,
                remoteAddr:  this.remoteAddr,
                localAddr:   this.localAddr,
                compression: s.recvCompress,
                wireLength:  Int64(frame.length),
                header:      mdata.clone()
            )
            sh.handleRPC(inHeader)
        }
        s.wq = WriteQuota(Int32(defaultWriteQuota))

        let rs: RegisterStream = RegisterStream(streamID: s.id, wq: s.wq)
        this.controlBuf.put(rs)
    }

    /*
     * If the data requested by the application is larger than the window size,
     * adjustWindow will send additional window updates on the initial window size of the stream.
     */
    func adjustWindow(s: Stream, n: UInt32): Unit {
        let w: UInt32 = s.fc.maybeAdjust(n)
        if (w > 0) {
            let owp: OutgoingWindowUpdate = OutgoingWindowUpdate(streamID: s.id, increment: w)
            this.controlBuf.put(owp)
        }
    }

    public func writeHeader(s: Stream, md: HashMap<String, Array<String>>): GrpcError {
        if (s.updateHeaderSent()) {
            return ErrIllegalHeaderWrite
        }
        if (s.getState() == streamDone) {
            return NULL_ERR
        }

        s.headerAddMD(md)
        let err: GrpcError = this.writeHeaderLocked(s)
        if (!err.isNull()) {
            return err
        }
        return NULL_ERR
    }

    public func write(s: Stream, hdr: Array<UInt8>, data: Array<UInt8>): GrpcError {
        if (!s.isHeaderSent()) {
            let err: GrpcError = this.writeHeader(s, EMPTY_MD)
            if (!err.isNull()) {
                return err
            }
        } else {
            if (s.getState() == streamDone) {
                return NULL_ERR
            }
        }
        let df: DataFrameCbItem = DataFrameCbItem(
            streamID:    s.id,
            h:           hdr,
            d:           data,
            onEachWrite: this.setResetPingStrikes
        )
        let err: GrpcError = s.wq.get(Int32(hdr.size + data.size))
        if (!err.isNull()) {
            return err
        }
        return this.controlBuf.put(df)
    }

    //Sends the flow state to the client and terminates the flow.
    //There are no other I/O operations that can be performed on this stream.
    public func writeStatus(s: Stream, st: GrpcError): GrpcError {
        if (s.getState() == streamDone) {
            return NULL_ERR
        }
        var trailingHeader: HeaderFrame = HeaderFrame()
        let flag: Bool = s.updateHeaderSent()

        var len: Int64 = HEADER_FIELDS_NUM_START
        if (!flag && s.header.size <= 0) {
            len = HEADER_FIELDS_NUM
        }

        var headerFields: Array<HeaderField> = Array<HeaderField>(len, item: EMPTY_HEADER_FIELD)
        if (!flag) {
            if (s.header.size > 0) {
                let err: GrpcError = this.writeHeaderLocked(s)
                if (!err.isNull()) {
                    return err
                }
            } else {
                headerFields[0] = HeaderField(":status", "200")
                let ctValue: String = contentType(s.contentSubtype)
                headerFields[1] = HeaderField("content-type", ctValue)
            }
        }
        headerFields[len-2] = HeaderField("grpc-status", itoa(Int64(st.code)))
        headerFields[len-1] = HeaderField("grpc-message", encodeGrpcMessage(st.message()))

        if (s.trailer.size > 0) {
            headerFields = appendHeaderFieldsFromMD(headerFields, s.trailer)
        }

        trailingHeader = HeaderFrame(
            streamID:  s.id,
            hf:        headerFields,
            endStream: true,
            onWrite:   this.setResetPingStrikes
        )

        let (success, err): (Bool, GrpcError) = this.controlBuf.execute(this.checkForHeaderListSize, trailingHeader)
        if (!success) {
            if (!err.isNull()) {
                return err
            }
            this.closeStream(s, true, ErrCodeInternal, false)
            return ErrHeaderListSizeLimitViolation
        }

        let rst: Bool = s.getState() == streamActive
        this.finishStream(s, rst, ErrCodeNo, trailingHeader, true)
        let num: Int64 = this.stats.size
        for (i in 0..num) {
            let sh: GrpcHandler = this.stats[i]
            sh.handleRPC(OutTrailer(trailer: s.trailer.clone()))
        }
        return NULL_ERR
    }

    protected func writeHeaderLocked(s: Stream): GrpcError {
        let flag: Bool = s.sendCompress.isEmpty()
        var len: Int64 = HEADER_FIELDS_NUM_START
        if (!flag) {
            len++
        }

        var headerFields: Array<HeaderField> = Array<HeaderField>(len, item: EMPTY_HEADER_FIELD)
        headerFields[0] = HeaderField(":status", "200")

        let ctValue: String = contentType(s.contentSubtype)
        headerFields[1] = HeaderField("content-type", ctValue)

        if (!flag) {
            headerFields[2] = HeaderField("grpc-encoding", s.sendCompress)
        }
        if (s.trailer.size > 0) {
            headerFields = appendHeaderFieldsFromMD(headerFields, s.header)
        }
        let hf: HeaderFrame = HeaderFrame(
            streamID:  s.id,
            hf:        headerFields,
            endStream: false,
            onWrite:   this.setResetPingStrikes
        )
        let (success, err): (Bool, GrpcError) = this.controlBuf.executeAndPut(checkForHeaderListSize, hf)
        if (!success) {
            if (!err.isNull()) {
                return err
            }
            this.closeStream(s, true, ErrCodeInternal, false)
            return ErrHeaderListSizeLimitViolation
        }
        let num: Int64 = this.stats.size
        for (i in 0..num) {
            let sh: GrpcHandler = this.stats[i]
            let outHeader: OutHeader = OutHeader(header: s.header.clone(), compression: s.sendCompress)
            sh.handleRPC(outHeader)
        }
        return NULL_ERR
    }

    func closeStream(s: Stream, rst: Bool, rstCode: UInt32, eosReceived: Bool): Unit {
        s.swapState(streamDone)
        this.deleteStream(s, eosReceived)
        let cs: CleanupStream = CleanupStream(
            streamID: s.id,
            rst:      rst,
            rstCode:  rstCode,
            onWrite:  defaultUnitToUnit
        )
        this.controlBuf.put(cs)
    }

    func setResetPingStrikes(): Unit {
        this.resetPingStrikes = 1
    }

    func checkForHeaderListSize(it: Any): Bool {
        if (this.maxSendHeaderListSize == 0) {
            return true
        }
        let isHeaderFrame: Bool = it is HeaderFrame
        if (isHeaderFrame) {
            let hdrFrame: HeaderFrame = (it as HeaderFrame).getOrThrow()
            let hf: Array<HeaderField> = hdrFrame.hf
            var sz: Int64 = 0
            for (i in 0..hf.size) {
                sz += hf[i].size()
                if (sz > Int64(this.maxSendHeaderListSize)) {
                    return false
                }
            }
        }
        return true
    }

    public func close(): Unit {
        var streams: HashMap<UInt32, Stream> = HashMap<UInt32, Stream>()
        synchronized(this.mu) {
            if (this.state == closing) {
                return
            }
            this.state = closing
            streams = this.activeStreams
            this.activeStreams = HashMap<UInt32, Stream>()
        }
        this.controlBuf.finish()
        this.conn.close()
        for ((k, s) in streams) {
            s.cancel
        }
        let num: Int64 = this.stats.size
        for (i in 0..num) {
            let sh: GrpcHandler = this.stats[i]
            let connEnd: ConnEnd = ConnEnd()
            sh.handleConn(connEnd)
        }
    }

    public func getRemoteAddr(): SocketAddress {
        return this.remoteAddr
    }

    public func drain(): Unit {
        synchronized(this.mu) {
            let ga: GoAway = GoAway(
                code: ErrCodeNo,
                debugData: EMPTY_ARRAY_UINT8,
                closeConn: true
            )
            this.controlBuf.put(ga)
        }
    }

    public func incrMsgSent(): Unit {
        this.czData.msgSent++
        this.czData.lastMsgSentTime = unixNano()
    }

    public func incrMsgRecv(): Unit {
        this.czData.msgRecv++
        this.czData.lastMsgRecvTime = unixNano()
    }

    func deleteStream(s: Stream, eosReceived: Bool): Unit {
        synchronized(mu) {
            match (this.activeStreams.get(s.id)) {
                case Some(v) =>
                    this.activeStreams.remove(s.id)
                    if (this.activeStreams.size == 0) {
                        this.idle = Time.now()
                    }
                case _ => ()
            }
        }
        if (isOn()) {
            if (eosReceived) {
                this.czData.streamsSucceeded++
            } else {
                this.czData.streamsFailed++
            }
        }
    }

    //Close the flow and put the tail headerFrame in controlbuf.
    func finishStream(s: Stream, rst: Bool, rstCode: UInt32, hdr: HeaderFrame, eosReceived: Bool): Unit {
        let oldState: UInt32 = s.swapState(streamDone)
        if (oldState == streamDone) {
            return
        }
        func onWriteInsideCS(): Unit {
            this.deleteStream(s, eosReceived)
        }
        hdr.cleanup = CleanupStream(
            streamID: s.id,
            rst:      rst,
            rstCode:  rstCode,
            onWrite: onWriteInsideCS
        )
        this.controlBuf.put(hdr)
    }
}


