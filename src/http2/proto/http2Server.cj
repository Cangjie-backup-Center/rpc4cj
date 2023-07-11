/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the http2server class.
 */

package http2.proto

from std import sync.*

let ERROR_CODE = HashMap<Int64, ErrorCodes> (
    [
        (0x0, ErrorCodes.NO_ERROR ),
        (0x1, ErrorCodes.PROTOCOL_ERROR),
        (0x2, ErrorCodes.INTERNAL_ERROR),
        (0x3, ErrorCodes.FLOW_CONTROL_ERROR),
        (0x4, ErrorCodes.SETTINGS_TIMEOUT),
        (0x5, ErrorCodes.STREAM_CLOSED),
        (0x6, ErrorCodes.FRAME_SIZE_ERROR),
        (0x7, ErrorCodes.REFUSED_STREAM),
        (0x8, ErrorCodes.CANCEL),
        (0x9, ErrorCodes.COMPRESSION_ERROR),
        (0xa, ErrorCodes.CONNECT_ERROR),
        (0xb, ErrorCodes.ENHANCE_YOUR_CALM),
        (0xc, ErrorCodes.INADEQUATE_SECURITY),
        (0xd, ErrorCodes.HTTP_1_1_REQUIRED)
    ]
)
let SETTINGS_FRAME_ARRAY : Array<Byte> =  [0x00, 0x00, 0x18, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x03, 0x00, 0x00, 0x00, 0x64, 0x00, 0x04, 0x00, 0x00, 0x40, 0x00, 0x00, 0x05, 0x00, 0x00, 0x40, 0x00, 0x00, 0x06, 0x00, 0x10, 0x01, 0x40]
let WINDOW_UPDATE_ARRAY : Array<Byte> =  [0x00, 0x00, 0x04, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00, 0x3f, 0xff, 0x00, 0x01]

// let SwitchingArr = b"HTTP/1.1 101 Switching Protocols\r\nConnection: Upgrade\r\nUpgrade: h2c\r\n\r\n"
let SwitchingArr: Array<Byte> = [0x48, 0x54, 0x54, 0x50, 0x2f, 0x31, 0x2e, 0x31, 0x20, 0x31, 0x30, 0x31, 0x20, 0x53, 0x77, 0x69,
                                0x74, 0x63, 0x68, 0x69, 0x6e, 0x67, 0x20, 0x50, 0x72, 0x6f, 0x74, 0x6f, 0x63, 0x6f, 0x6c, 0x73,
                                0x0d, 0x0a, 0x43, 0x6f, 0x6e, 0x6e, 0x65, 0x63, 0x74, 0x69, 0x6f, 0x6e, 0x3a, 0x20, 0x55, 0x70,
                                0x67, 0x72, 0x61, 0x64, 0x65, 0x0d, 0x0a, 0x55, 0x70, 0x67, 0x72, 0x61, 0x64, 0x65, 0x3a, 0x20,
                                0x68, 0x32, 0x63, 0x0d, 0x0a, 0x0d, 0x0a]
@when[os == "linux"]
func GetLocalIP(): String {
    return "0.0.0.0"
}

@when[os == "windows"]
func GetLocalIP(): String {
    return "127.0.0.1"
}

let localIP: String = GetLocalIP()
let badRequestPrefix = b"HTTP/1.1 400 \r\nContent-Type: text/html;charset=utf-8\r\nContent-Language: zh-CN\r\nContent-Length: 0\r\nDate: "
let badRequestSuffix = b"\r\nConnection: close\r\n\r\n"
// Log configuration class, continuously updated.
public class Http2Cfg {
    public var ishttp2:             Bool
    public var logLevel:            LogLevel
    public var logFile:             ?String
    public var logBuff:             ?Int64
    public var logOpenMode:         OpenOption
    public var shutdownPort:        UInt16
    public var serverPort:          UInt16
    public var headerTableSize:     Int64
    public var pushEnabled:         Int64
    public var maxConcurrentStreams:Int64
    public var initialWindowSize:   Int64
    public var maxFrameSize:        Int64
    public var maxHeaderListSize:   Int64
    public init(
            http2!:                 Bool        = true,         // Http2 is not enabled by default
            logLevel!:              LogLevel    = INFO,         // Log level, info by default
            logFile!:               ?String     = None,         // Log output file Print on console by default
            logBuff!:               ?Int64      = None,         // Log cache size, no cache by default
            logOpenMode!:           OpenOption  = CreateOrAppend, // Output log form, append after text by default
            shutdownPort!:          UInt16      = 58005,        // The listening off port number is 8005 by default
            serverPort!:            UInt16      = 8080,         // The listening service port number is 8080 by default
            headerTableSize!:       Int64       = initialHeaderTableSize,           // The size of the hpack table in the default header frame
            pushEnabled!:           Int64       = initEnablePush,                                // Default server does not push
            maxConcurrentStreams!:  Int64       = defaultMaxConcurrentStreams,      // Default maximum current flow total
            initialWindowSize!:     Int64       = globalinitialWindowSize,          // Default maximum open traffic window // TODO
            maxFrameSize!:          Int64       = initialMaxFrameSize,               // Default maximum send and receive frame size
            maxHeaderListSize!:     Int64       = initialMaxHeadListSize            // Default maximum send and receive frame size
    ) {
        this.ishttp2                = http2
        this.logLevel               = logLevel
        this.logFile                = logFile
        this.logBuff                = logBuff
        this.logOpenMode            = logOpenMode
        this.shutdownPort           = shutdownPort
        this.serverPort             = serverPort
        this.headerTableSize        = headerTableSize
        this.pushEnabled            = pushEnabled
        this.maxConcurrentStreams   = maxConcurrentStreams
        this.initialWindowSize      = initialWindowSize
        this.maxFrameSize           = maxFrameSize
        this.maxHeaderListSize      = maxHeaderListSize
    }
}

func setHttp2configALPN(cfg: TlsServerConfig): TlsServerConfig{
    var tlscfg = cfg
    tlscfg.alpnList = ["h2", "http/1.1"]
    return tlscfg
}

// HTTP2 server.
public open class H2Server <: H1Server {
    protected let logger:       Http2Logger
    protected var isOpenLog:    Bool
    protected let globalCfg:    Http2Cfg
    protected var connectConfig: H2Config
    protected var myServerOpen: AtomicBool = AtomicBool(true)
    let conns:        LinkedList<H2ServerConn> = LinkedList<H2ServerConn>()
    public prop let serverOpen: Bool { get() { return this.myServerOpen.load() } }

    init(handler: Handler, h2cfg: Http2Cfg) {
        super(handler)
        this.logger = Http2Logger()
        match (h2cfg.logFile) {
            case Some(v) => 
                try {
                    let file = fs.File(v, h2cfg.logOpenMode)
                    this.logger.setOutput(file)
                } catch (e: Exception) {
                    this.logger.error(e.message)
                }
            case None => ()
        }
        match (h2cfg.logLevel) {
            case OFF => this.isOpenLog = false
            case _ => this.isOpenLog = true
        }
        this.logger.level = h2cfg.logLevel
        this.globalCfg = h2cfg
        this.connectConfig = H2Config(h2cfg.headerTableSize,h2cfg.pushEnabled,h2cfg.maxConcurrentStreams,h2cfg.initialWindowSize,h2cfg.maxFrameSize, h2cfg.maxHeaderListSize)
    }

    init (handler: Handler, cfg: TlsServerConfig, h2cfg: Http2Cfg) {
        super(handler, setHttp2configALPN(cfg))
        this.logger = Http2Logger()
        this.logger.level = h2cfg.logLevel
        match (h2cfg.logLevel) {
            case OFF => this.isOpenLog = false
            case _ => this.isOpenLog = true
        }
        this.globalCfg = h2cfg
        this.connectConfig = H2Config(h2cfg.headerTableSize,h2cfg.pushEnabled,h2cfg.maxConcurrentStreams,h2cfg.initialWindowSize,h2cfg.maxFrameSize, h2cfg.maxHeaderListSize)
    }

    public static func createH2Server(handler: Handler, h2cfg: Http2Cfg): H2Server {
        return H2Server(handler, h2cfg)
    } 

    public static func createH2Server(handler: Handler, cfg: TlsServerConfig, h2cfg: Http2Cfg): H2Server {
        return H2Server(handler, cfg, h2cfg)
    }

    protected open func doClosedServer(serverPort: UInt16): Unit {
        var closeSocket: ?Socket = None
        try {
            let closedServer = SocketServer(TCP, localIP, globalCfg.shutdownPort)
            if (this.isOpenLog) {
                this.logger.info("Listening on port:${globalCfg.shutdownPort}, close the port.")
            }
            closeSocket = closedServer.accept()
        } catch (e: Exception){
            let closedServer = SocketServer(TCP, localIP, 0)
            if (this.isOpenLog) {
                this.logger.warn("The port number is occupied and port ${this.globalCfg.shutdownPort} is discarded, Enabling other ports: ${closedServer.port}")
            }
            closeSocket = closedServer.accept()
        }
        try {
            closeSocket.getOrThrow().close()
        } catch (e: Exception){
            if (this.isOpenLog) {
                this.logger.error("A serious error occurred in the Cangjie server. Please check the log. If the server cannot be shut down, please kill the process.")
            }
        }
        // TODO You need to listen to a special code stream before shutting down the server.
        if (this.isOpenLog) {
            this.logger.info("Shutting down the cangjie server... ...")
        }
        this.myServerOpen.store(false)
        try {
            let conn = Socket(TCP, "127.0.0.1", serverPort)
            conn.connect()
            conn.close()
        } catch (e: Exception) {
            ()
        }
    }
    
    public open func listenAndServe(): Unit {
        try {
            if (this.isOpenLog) {
                this.logger.info("Cangjie Server Running, HTTP/2.0 protocol:${this.globalCfg.ishttp2}")
            }
            if (super.isClosed()) {
                throw IllegalArgumentException("Server closed")
            }
            match (this.tlsCfg) {
                case Some(v) =>
                    if (this.isOpenLog) {
                        this.logger.info("Listening on port:${port}. Service port. TLS: true, H2: true.")
                    }
                    this.serve(TlsSocketServer(SocketNet.TCP, localIP, port, v))
                case None =>
                    if (this.isOpenLog) {
                        this.logger.info("Listening on port:${port}. Service port. TLS: false, H2C: true.")
                    }
                    this.serve(SocketServer(SocketNet.TCP, localIP, port))
            }
        } catch (e: Exception) {
            if (this.isOpenLog) {
                this.logger.error("H2Server.listenAndServe - ${e.toString()}")
            }
            if (e.message.contains("10048: Unknown error")){
                throw Exception("Address already in use.")
            }
        } finally {
            this.close()
        }
    }

    public override open func serve(listener: SocketServer): Unit {
        listener.noDelay = true
        listener.quickAck = true
        spawn {
            this.doClosedServer(listener.port)
        }
        if (tlsEnabled()) {
            throw HttpException("The server is http server, server function need param of TlsSocketServer type..")
        }
        if (this.isAddingSocketServerList.load()) {
            this.socketServerList.append(SockServer.SocketS(listener))
        }
        this.globalCfg.serverPort = listener.port
        for (f in onStart) {
            f(listener)
        }
        while (this.serverOpen) {
            if (this.isClosed()) {
                return
            }
            let socket = try { 
                listener.accept(TIMEOUT_100ms)
            } catch (e: Exception) {
                continue
            }
            spawn {
                this.spawnServe(SockServer.build(listener), SyncSockClient.build(socket))
            }
        }
        return 
    }

    // Upgrade-Insecure-Requests. todo
    public override open func serve(listener: TlsSocketServer): Unit {
        spawn {
            this.doClosedServer(listener.port)
        }
        if (!this.tlsEnabled()) {
            throw HttpException("The server is http server, server function need param of TlsSocketServer type..")
        }
        if (this.isAddingSocketServerList.load()) {
            this.socketServerList.append(SockServer.TlsS(listener))
        }
        this.globalCfg.serverPort = listener.port
        for (f in this.onStart) {
            f(listener.socketServer)
        }
        while (this.serverOpen) {
            let socket = try{
                listener.accept()
            } catch (e: Exception) {
                continue
            }
            spawn {
                this.spawnServe(SockServer.build(listener), SyncSockClient.build(socket))
            }
        }
        return 
    }

    /* Child thread function of function serve */
    @overflowWrapping
    protected open func spawnServe(listener: SockServer, socket: SyncSockClient) {
        if (this.isClosed()) { 
            return
        }
        for (f in this.afterAccept) {
            f(listener.socketServer, socket.socket)
        }
        var reader = HttpReader(socket)
        if (reader.isClosed()) {
            return
        }
        let (startLine, header, body, _): (String, Header, ByteArrayStream, ByteArrayStream) = try{
            reader.serverRun()
            reader.getData()
        } catch (e: IllegalArgumentException) {
            this.logger.error("not a correct http protocol request.")
            socket.write(badRequestPrefix)
            socket.write(appendTime().toUtf8Array())
            socket.writeAndFlush(badRequestSuffix)
            socket.close()
            throw e
        }
        if (this.isOpenLog) {
            this.logger.info(startLine)
        }
        if (doUpgrade(header)) {
            var url = match (socket.sockClient) {
                case SocketC(s) => "http://"
                case TlsC(s) => "https://"
            }
            let startLineArgs = startLine.split(' ')
            for (head in header) {
                if (head[0] == "Host" || head[0] == "host") {
                    url = url + "${head[1][0]}${startLineArgs[1]}"
                    break
                }
            }
            socket.writeAndFlush(SwitchingArr)
            this.doMagic(socket, Request(getRequestMethod(startLineArgs[0]), url, body))
        } else if (startLine == "PRI * HTTP/2.0") {
            try {
                socket.write(SETTINGS_FRAME_ARRAY)
                socket.write(WINDOW_UPDATE_ARRAY)
                socket.flush()
                this.conns.append(H2ServerConn.createServerConn(this, socket, this.connectConfig, unresolved: reader.getUnresolve()))
            } catch (e: Exception) {
                this.handle(reader)
            }
        } else {
            this.readerList.append(reader)
            this.handle(reader)
        }
    }

    func doUpgrade(header: Header): Bool {
        match ((header.get("Upgrade"), header.get("Connection"), header.get("HTTP2-Settings"))) {
            case (Some(upgrade), Some(connection), Some(settings)) =>
                if (!upgrade.contains("h2c")) {
                    return false
                }
                if (!connection.contains("HTTP2-Settings")) {
                    return false
                }
                let arr = base64UrlDecode(settings)
                if (arr.size % 6 != 0) {
                    return false
                }
                var index = 0
                while (index < arr.size) {
                    let id = Int64(arr[index]) << 8 | Int64(arr[index + 1])
                    if (id < 1 || id > 6) {
                        return false
                    }
                    this.connectConfig[id] = Int64(arr[index + 2]) << 24 | Int64(arr[index + 3]) << 16 | Int64(arr[index + 4]) << 8 | Int64(arr[index + 5])
                    index += 6
                }
                return true
            case _ => false
        }
    }

    func doMagic(socket: SyncSockClient, req: Request) {
        try {
            let data = Array<UInt8>(128, item: 0)
            let size = socket.read(data)
            for (m in 0..defaultRequestBytes.size where defaultRequestBytes[m] != data[m]) {
                return
            }
            socket.write(SETTINGS_FRAME_ARRAY)
            socket.write(WINDOW_UPDATE_ARRAY)
            socket.flush()
            this.conns.append(H2ServerConn.createServerConn(this, socket, this.connectConfig, req, unresolved: data[24..size]))
        } catch (e: Exception) {
            throw Exception()
        }
    }
}

open class H2ServerConnReadLoop {
    protected var sc: H2ServerConn
    protected var socket: SyncSockClient
    private let lock = ReentrantMutex()
    private var errCode: ?ErrorCodes = None
    public prop var errorCode: ?ErrorCodes {
        get() {
            synchronized(lock) {
                return this.errCode
            }
        }
        set (value) {
            synchronized(lock) {
                this.errCode = value
            }
        }
    }

    prop let isNoError: Bool {
        get() {
            match (this.errCode) {
                case Some(v) => false
                case None => true
            }
        }
    }
    public init (sc: H2ServerConn, s: SyncSockClient) {
        this.sc = sc
        this.socket = s
    }

    public open func run(): ?ErrorCodes {
        var length = -1
        let logger = this.sc.server.logger
        let framedecode = FramesDecoder(doProcessFrames)
        try {
            while (this.isNoError) {
                let connReadCache: Array<UInt8> = Array<UInt8>(1 << 10, item: 0)
                match (this.sc.unresolvedArr) {
                    case Some(unresolve) =>
                        framedecode.decode(ByteBuffer.wrap(unresolve))
                        this.sc.unresolvedArr = None
                    case None =>
                        length = this.socket.read(connReadCache)
                        if (length <= 0) {
                            continue
                        }
                        framedecode.decode(ByteBuffer.wrap(connReadCache, 0, length))
                }
                if (this.sc.server.isOpenLog) {
                    logger.debug("Reading, Read bytes in socket: ${length}")
                    var n = if (length == -1) {
                        0
                    } else {
                        length
                    }
                    logger.trace("Reading, ${connReadCache[0..n]}")
                }
                length = -1
            }
            return this.errorCode
        } catch (e: DynamicTableSizeUpdateException | HpackDecodeException) {
            return COMPRESSION_ERROR
        } catch (e: SocketException) {
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.warn("Remote connection closed")
            }
            return CONNECT_ERROR
        } catch (e: Exception) {
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.error("Server protocol processing error.")
            }
            return PROTOCOL_ERROR
        }
    }

    func doProcessFrames(frame: Http2Frame): Unit {
        match (frame.TYPE) {
            case 0x06 => this.processPing((frame as PingFrame).getOrThrow())                // PING
            case 0x04 => this.processSettings((frame as SettingsFrame).getOrThrow())        // SETTINGS
            case 0x07 => this.processGoAway((frame as GoAwayFrame).getOrThrow())            // GOAWAY
            case 0x03 => this.processRstSream((frame as ResetFrame).getOrThrow())           // RST_STREAM
            case 0x01 => this.processHeaders((frame as HeadersFrame).getOrThrow())          // HEADERS
            case 0x00 => this.processData((frame as DataFrame).getOrThrow())                // DATA
            case 0x08 => this.processWindowUpdate((frame as WindowUpdateFrame).getOrThrow())// WINDOW_UPDATE
            case 0x02 => this.processPriority((frame as PriorityFrame).getOrThrow())        // PriorityFrame
            case 0x09 => this.processContinuation((frame as ContinuationFrame).getOrThrow())        // ContinuationFrame
            case 0x05 => this.processPushPromise((frame as PushPromiseFrame).getOrThrow())          // ContinuationFrame
            case -1   => this.errorCode = ERROR_CODE[(frame as MalformedFrame).getOrThrow().errorCode]
            case _ =>
                this.sc.server.logger.error("The [${frame.TYPE}] frame sent by the far end is not supported, frame message: ${frame}")
        }
    }

    // DATA          0
    protected open func processData(data: DataFrame): Unit {
        let frameData: Collection<ByteBuffer> = data.data
        var buf: StringBuilder = StringBuilder()
        for(bBuffer in frameData) {
            buf.append(String.fromUtf8(ByteBufferToArray(bBuffer)))
        }
        if (buf.toString().contains("Content-Disposition") && buf.toString().contains("Content-Type") && buf.toString().contains("filename=") && buf.toString().contains("name=")) {
            this.parserFile(buf.toString())
        }
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send DATA frame")
            var datas = ""
            for (b in data.data) {
                datas += ByteBufferToArray(b).toString()
            }
            this.sc.server.logger.trace("Received, remote send DATA frame, type=${data.TYPE}, length=${data.length}, streamid=${data.streamid}, flags=${data.flags}, data=${datas}")
        }
        let id = data.streamid
        if (Int64(id) % 2 != 1) {
            this.errorCode = PROTOCOL_ERROR
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.error("processData: Int64(id) % 2 != 1")
            }
            return
        }
        updateStreamState(this.sc.streamMap[id].getOrThrow(), Action.RECV, StreamAction.DATA)
        if (this.sc.streamMap.contains(id)) { 
            if (this.sc.streamMap[id].getOrThrow().resetQueued) {
                return
            }
            if (this.sc.streamMap[id].getOrThrow().state == HALF_CLOSED_REMOTE) {
                this.errorCode = STREAM_CLOSED
                return 
            }
            let stateTemp = this.sc.streamMap[id].getOrThrow().state 
            if (stateTemp == StreamState.IS_CLOSED) {
                this.errorCode = PROTOCOL_ERROR
                if (this.sc.server.isOpenLog) {
                    this.sc.server.logger.error("processData: stateTemp == StreamState.IS_CLOSED")
                }
                return 
            }
            this.sc.streamMap[id].getOrThrow().putDataFrame(data)
            return
        }
        this.errorCode = PROTOCOL_ERROR
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.error("processData: !this.sc.streamMap.contains(id)")
        }
    }

    private func parserFile(str: String) {
        let strl: Int64 = str.indexOf("filename").getOrThrow()
        let strIndex: Int64 = str.indexOf('\"',strl).getOrThrow()
        let str2: Int64 = str.indexOf('\"',strIndex+1).getOrThrow()
        let filename: String = str.substring(strIndex+1, str2-strIndex-1)
        let str4: Int64 = str.indexOf("\r\n\r\n").getOrThrow()
        let str5: Int64 = str.indexOf("------WebKitFormBoundaryari0emH33oMihIU4--",str4+4).getOrThrow()
        let filedata = str.substring(str4+4, str5-str4-6)
        let path = getcwd()+"/"+filename
        let fs: File = File(path,CreateOrTruncate(false))
        if (fs.canWrite()) {
	        let readFile = fs.write(filedata.toUtf8Array())
	        fs.flush()
	        fs.close()
        } else {
            throw WriteException("Can not write file")
        }
    }

    // HEADER        1
    protected open func processHeaders(header: HeadersFrame): Unit {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send HEADERS frame")
            var datas = ""
            for (b in header.headerBlocks) {
                datas += ByteBufferToArray(b).toString()
            }
            this.sc.server.logger.trace("Received, remote send HEADERS frame, type=${header.TYPE}, length=${header.length}, streamid=${header.streamid}, flags=${header.flags}, headers=${datas}")
        } 
        // conn.streamMap
        let id = header.streamid
        if (Int64(id) % 2 != 1 || id == header.streamDependency || id < this.sc.currentClientStreamID) {
            this.errorCode = PROTOCOL_ERROR
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.error("processHeaders: Int64(id) % 2 != 1 || id == header.streamDependency || id < this.sc.currentClientStreamID")
            }
            return
        }
        if (this.sc.concurrentStreams.load() >= this.sc.connCfg.MAX_CONCURRENT_STREAMS) {
            this.errorCode = REFUSED_STREAM
            return
        }
        this.sc.concurrentStreams.fetchAdd(1)
        if (this.sc.streamMap.contains(id)) {
            updateStreamState(this.sc.streamMap[id].getOrThrow(), Action.RECV, StreamAction.HEADERS)
            if (this.sc.streamMap[id].getOrThrow().resetQueued) {
                return
            }
            this.sc.streamMap[id].getOrThrow().putHeaderFrame(header)
            return
        }
        this.sc.currentClientStreamID = id
        let stream = H2ServerStream.newStream(id, this.sc)
        updateStreamState(this.sc.streamMap[id].getOrThrow(), Action.RECV, StreamAction.HEADERS)
        stream.putHeaderFrame(header)
        return
    }

    // PRIORITY      2
    func processPriority(pri: PriorityFrame): Unit {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send PRIORITY frame")
            this.sc.server.logger.trace("Received, remote send PRIORITY frame, type=${pri.TYPE}, length=${pri.length}, streamid=${pri.streamid}, flags=${pri.flags}")
        } 
        // The flow identifier of PRIORITY frame is 0x0, and the receiver needs to respond to PROTOCOL_ ERROR type connection error.
        if (pri.streamid == 0 || pri.streamid == pri.streamDependency) {
            this.errorCode = PROTOCOL_ERROR
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.error("processPriority -1")
            }
            return
        }
        updateConnState(this.sc, Action.RECV, ConnAction.PRIORITY)
        match (this.sc.streamMap.get(pri.streamid)) {
            case Some(v) =>
                match (v) {
                    case Some(strm) =>
                         if (!strm.req.getOrThrow().endStream) {
                            this.errorCode = PROTOCOL_ERROR
                            return
                        }
                    case None => ()
                }
            case None => ()
        }
    }

    // RST_STREAWM   3
    // Field list: - error code: error code. A 32-bit unsigned natural number indicates the error reason why the stream is closed.
    // Precautions: - received RST_ For a stream frame, the corresponding stream needs to be closed, so the stream must also be closed- The recipient cannot send any frames on this stream- The sending end needs to be prepared. The receiving end receives rst_ The frame sent before the stream frame needs to be processed- If the flow identifier is 0x0, the receiver needs to respond to protocol_ Error type connection error- When the stream is in idle state, RST cannot be sent_ Stream frame, otherwise the receiver will reply with prootocol_ Error type connection error.
    protected open func processRstSream(ret: ResetFrame): Unit {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send RST_STREAM frame")
            this.sc.server.logger.trace("Received, remote send RST_STREAM frame, type=${ret.TYPE}, length=${ret.length}, streamid=${ret.streamid}, flags=${ret.flags}, errorCode=${ret.errorCode}")
        } 
        //If the stream identifier is 0x0, the receiver needs to respond to PROTOCOL_ ERROR type connection error.
        if (ret.streamid == 0) {
            this.errorCode = PROTOCOL_ERROR
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.error("processRstSream: ret.streamid == 0")
            }
            return
        }
        updateStreamState(this.sc.streamMap[ret.streamid].getOrThrow(), Action.RECV, StreamAction.RST_STREAM)
        match (this.sc.streamMap.get(ret.streamid)) {
            case None => 
                this.errorCode = PROTOCOL_ERROR
                if (this.sc.server.isOpenLog) {
                    this.sc.server.logger.error("processRstSream: None")
                }
                return
            case Some(v) => 
                match (v) {
                    case Some(stream) =>
                        match (stream.state) {
                            case IDLE => 
                                this.errorCode = PROTOCOL_ERROR
                                if (this.sc.server.isOpenLog) {
                                    this.sc.server.logger.error("processRstSream: IDLE")
                                }
                                return
                            case _ => ()
                        }
                    case None => ()
                }
        }
        this.sc.streamMap[ret.streamid].getOrThrow().state = IS_CLOSED
    }

    // SETTINGS      4
    protected open func processSettings(settings: SettingsFrame): Unit {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send SETTINGS frame")
            this.sc.server.logger.trace("Received, remote send SETTINGS frame, type=${settings.TYPE}, length=${settings.length}, streamid=${settings.streamid}, flags=${settings.flags}, settings=${settings}")
        }
        if (settings.flags == 0x1 ) {
            return
        } 
        this.sc.isEmptySetting.store(false)
        this.sc.hpackDecode.http2HeaderTableSize = settings[1] ?? initialHeaderTableSize
        for (i in 1..=6) {
            match (settings[i]) {
                case None => ()
                case Some(v) =>
                    this.sc.connCfg[i] = v
                    if (i == 4) {
                        this.sc.windowUpdateSum = AtomicInt64(v)
                    }
            }
        }
        this.sc.conn.writeAndFlush(SettingsFrame(SettingsFrame.ACK))
    }

    // PUSH_PROMISE  5
    protected open func processPushPromise(push: PushPromiseFrame): Unit {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.error("processPushPromise")
        }
        updateStreamState(this.sc.streamMap[push.streamid].getOrThrow(), Action.RECV, StreamAction.PUSH_PROMISE)
        this.errorCode = PROTOCOL_ERROR // PUSH_PROMISE frames MUST NOT be sent by the client.
        
    }

    // PING          6
    protected open func processPing(ping: PingFrame): Unit {
        if (ping.flags == 0x1) {
            return   // Peer initiated response ACK
        }
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send PING frame")
            this.sc.server.logger.trace("Received, remote send PING frame, type=${ping.TYPE}, length=${ping.length}, streamid=${ping.streamid}, flags=${ping.flags}, data=${ping.data}")
        }
        ping.flags = 0x1
        this.sc.conn.writeAndFlush(ping)
    }
    // GOAWAY        7
    protected open func processGoAway(goaway: GoAwayFrame): Unit {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send GOAWAY frame")
            this.sc.server.logger.trace("Received, remote send GOAWAY frame, type=${goaway.TYPE}, length=${goaway.length}, streamid=${goaway.streamid}, flags=${goaway.flags}, data=${goaway.debugData}")
        } 
        this.errorCode = NO_ERROR
    }

    // WINDOW_UPDATE 8
    protected open func processWindowUpdate(windows: WindowUpdateFrame): Unit  {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send WINDOW_UPDATE frame")
            this.sc.server.logger.trace("Received, remote send WINDOW_UPDATE frame, type=${windows.TYPE}, length=${windows.length}, streamid=${windows.streamid}, flags=${windows.flags}, update=${windows.update}")
        } 
        if (windows.update == 0) {
            this.errorCode = PROTOCOL_ERROR
            return
        }
        if (windows.streamid == 0) {
            this.sc.windowUpdateSum.fetchAdd(windows.update)
            if (this.sc.windowUpdateSum.load() >= Int64(Int32.Max)) {
                this.errorCode = FLOW_CONTROL_ERROR
                return
            }
            return
        }
        this.sc.streamMap[windows.streamid].getOrThrow().windowUpdate += windows.update
        this.sc.windowUpdateSum.fetchAdd(windows.update)
        if (this.sc.streamMap[windows.streamid].getOrThrow().windowUpdate >= Int64(Int32.Max)) {
            updateStreamState(this.sc.streamMap[windows.streamid].getOrThrow(), Action.SEND, StreamAction.RST_STREAM)
            this.sc.conn.write(ResetFrame(windows.streamid, ErrorFrame.LET_FLOW_CONTROL_ERROR))
            this.sc.conn.flush()
            return  // 6.9.1 Sends multiple WINDOW_UPDATE frames increasing the flow control window to above 2^31-1 on a stream, The endpoint MUST sends a RST_STREAM frame with a FLOW_CONTROL_ERROR code.
        }
        updateStreamState(this.sc.streamMap[windows.streamid].getOrThrow(), Action.RECV, StreamAction.WINDOW_UPDATE)
        match (this.sc.streamMap.get(windows.streamid)) {
            case None => 
                this.errorCode = PROTOCOL_ERROR
                if (this.sc.server.isOpenLog) {
                    this.sc.server.logger.error("processWindowUpdate: None")
                }
                return
            case Some(v) =>
                match (v) {
                    case Some(stream) =>
                        match (stream.state) {
                            case IDLE => 
                                this.errorCode = PROTOCOL_ERROR
                                if (this.sc.server.isOpenLog) {
                                    this.sc.server.logger.error("processWindowUpdate: IDLE")
                                }
                                return
                            case _ => ()
                        }
                    case None => ()
                }
        }
    }

    // CONTINUATION  9
    func processContinuation(cont: ContinuationFrame): Unit {
        if (this.sc.server.isOpenLog) {
            this.sc.server.logger.debug("Received, remote send CONTINUATION frame")
            this.sc.server.logger.trace("Received, remote send CONTINUATION frame, type=${cont.TYPE}, length=${cont.length}, streamid=${cont.streamid}, flags=${cont.flags}")
        }
        let stream = this.sc.streamMap[cont.streamid].getOrThrow()
        let stateTemp = this.sc.streamMap[cont.streamid].getOrThrow().state 
        if (stateTemp == StreamState.IS_CLOSED) {
            this.errorCode = PROTOCOL_ERROR
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.error("processContinuation: stateTemp == StreamState.IS_CLOSED")
            }
            return
        }
        updateStreamState(this.sc.streamMap[cont.streamid].getOrThrow(), Action.RECV, StreamAction.HEADERS)
        match (stream.state) {
            case IDLE => 
                this.errorCode = PROTOCOL_ERROR
                if (this.sc.server.isOpenLog) {
                    this.sc.server.logger.error("processContinuation: IDLE")
                }
                return
            case _ => ()
        }
        stream.putHeaderFrame(cont)
    }
}

