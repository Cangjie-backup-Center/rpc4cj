package http2.proto
from std import runtime.*

open class H2ServerConn {
    protected var conn:             SyncSockClient
    protected var server:           H2Server
    protected var remoteAddrStr:    SocketAddress
    protected var connCfg:          H2Config
    protected var currentClientStreamID  : Int64
    protected var unresolvedArr:    ?Array<UInt8>       = None
    protected var myNextStreamPushID: AtomicUInt32      = AtomicUInt32(2)
    protected let hpackDecode:      Decoder             = Decoder.newDecode()
    protected let hpackEncode:      Encoder             = Encoder.newEncoder()
    protected let isClosed:         AtomicBool          = AtomicBool(false)
    let streamMap:        SyncMap<Int64, ?H2ServerStream> = SyncMap<Int64, ?H2ServerStream>()
    protected let handler:          Handler
    protected var isEmptySetting:   AtomicBool = AtomicBool(true)
    protected var concurrentStreams: AtomicInt64 = AtomicInt64(0)
    private let lock = ReentrantMutex()
    var connState: ConnectionState = IDLE
    protected var windowUpdateSum: AtomicInt64 = AtomicInt64(globalinitialWindowSize)

    protected init(servers: H2Server, socket: SyncSockClient, cfg: H2Config) {
        this.handler                    = servers.handler
        this.server                     = servers
        this.conn                       = socket
        this.currentClientStreamID      = 0
        this.remoteAddrStr              = socket.remoteAddress
        this.connCfg                    = cfg
    }

    public static func createServerConn(servers: H2Server, socket: SyncSockClient, cfg: H2Config, unresolved!: ?Array<UInt8> = None): H2ServerConn {
        return doCreateServerConn(H2ServerConn(servers, socket, cfg), unresolved: unresolved)
    }
    
    public static func createServerConn(servers: H2Server, socket: SyncSockClient, cfg: H2Config, req: Request, unresolved!: ?Array<UInt8> = None): H2ServerConn {
        let connection = H2ServerConn(servers, socket, cfg)
        H2ServerStream.newFristUpgradeStream(connection, req)
        return doCreateServerConn(connection, unresolved: unresolved)
    }
    
    protected static func doCreateServerConn(serConn: H2ServerConn, unresolved!: ?Array<UInt8> = None): H2ServerConn {
        serConn.unresolvedArr = unresolved
        serConn.doReadAndHandle()
        if (serConn.server.isOpenLog) {
            serConn.server.logger.info("Connection builded: ${serConn.remoteAddrStr}")
        }
        return serConn
    }

    protected prop nextStreamPushID: UInt32 {
        get() {
            let next = myNextStreamPushID.load()
            if (Int64(next) > (server.globalCfg.maxConcurrentStreams)) {
                throw Http2Exception("Maximum number of streams exceeded.")
            }
            myNextStreamPushID.fetchAdd(2)
            return next
        }
    }

    protected open func doReadAndHandle(): Unit {
        let readLoop = H2ServerConnReadLoop(this, this.conn)
        Timer(start: Duration.second*(2), task:{ =>
            if(this.isEmptySetting.load()){
                if (this.server.isOpenLog){
                    this.server.logger.warn("The client sets the frame sending timeout")
                }
                this.conn.write(GoAwayFrame(this.currentClientStreamID, Int64(ErrorCodes.SETTINGS_TIMEOUT.value())))
                this.conn.flush()
                this.conn.close()
            }
        })
        spawn {
            try {
                match(readLoop.run()) {
                    case Some(v) => this.conn.write(GoAwayFrame(0, v.value()))
                    case None => ()
                }
                this.conn.flush()
                this.conn.close()
            } catch (e: Exception) {
                ()
            } finally {
                this.close()
            }
        }
    }

    private func close () {
        this.isClosed.store(true)
        this.streamMap.clear()
        this.hpackDecode.clear()
        this.hpackEncode.clear()
        this.conn.close()
    }
}

open class H2ServerStream {
    public let ID:              Int64
    protected var sc:           H2ServerConn
    protected var state:        StreamState = IDLE
    protected var resp:         ?H2Response = None
    protected var req:          ?H2Request  = None
    protected var resetQueued:  Bool        = false
    protected var windowUpdate: Int64       = 0

    protected init (id: Int64, conn: H2ServerConn) {
        this.ID = id
        this.sc = conn
    }

    public func isPushed(): Bool {
        return this.ID % 2 == 0
    }

    public static func newStream(id: Int64, conn: H2ServerConn): H2ServerStream {
        let stream = H2ServerStream(id, conn)
        conn.streamMap.put(id, stream)
        return stream
    }

    protected static func newFristUpgradeStream(conn: H2ServerConn, request: Request) {
        spawn {
            let stream = H2ServerStream(1, conn)
            conn.streamMap.put(1, stream)
            conn.concurrentStreams.fetchAdd(1)
            let rws: ResponseWriterState = ResponseWriterState(stream, H2Request(request), stream.sc)
            stream.sc.handler.serveHTTP(rws, request)
            rws.serve()
            conn.conn.flush()
        }
    }

    public open func putHeaderFrame(header: HeaderFrame): Unit {
        match (req) {
            case Some(r) => r.appendHeader(header)
            case None =>
                let re = H2Request(this.sc.hpackDecode)
                re.appendHeader(header)
                this.req = re
        }
        if (this.req.getOrThrow().endStream) {
            updateStreamState(this, Action.RECV, StreamAction.END_STREAM)
            let request = this.req.getOrThrow()
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.info("[putHeaderFrame] ${request.method.toString()} ${request.requestURI} ${request.proto}")
            }
            let rws: ResponseWriterState = ResponseWriterState(this, this.req.getOrThrow(), this.sc)
            this.sc.handler.serveHTTP(rws, this.req.getOrThrow().req)
            rws.serve()
            sc.conn.flush()
            this.clear()
            this.sc.streamMap.put(ID, Option<H2ServerStream>.None)
        }
    }

    public open func putDataFrame(data: DataFrame): Unit {
        this.req.getOrThrow().appendData(data)
        if (this.req.getOrThrow().endStream) {
            updateStreamState(this, Action.RECV, StreamAction.END_STREAM)
            let request = this.req.getOrThrow()
            if (this.sc.server.isOpenLog) {
                this.sc.server.logger.info("[putDataFrame] ${request.method.toString()} ${request.requestURI} ${request.proto}")
            }
            let rws: ResponseWriterState = ResponseWriterState(this, this.req.getOrThrow(), this.sc)
            this.sc.handler.serveHTTP(rws, this.req.getOrThrow().req)
            rws.serve()
            sc.conn.flush()
            this.clear()
            this.sc.streamMap.put(ID, Option<H2ServerStream>.None)
        }
    }

    protected func clear() {
        this.resp = None
        this.req = None
    }
}

