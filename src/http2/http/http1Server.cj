/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */
/**
 * @file The file declars the Server class.
 */

package http2.http


from std import convert.*
from std import sync.*
from std import unicode.*
from std import socket.*


public let TIMEOUT_100ms = Duration.millisecond*(100)

public open class H1Server {
    public var port: UInt16 = 0
    public var handler: Handler
    protected var tlsCfg: Option<TlsServerConfig> = None
    public var readTimeout: Duration = Duration.nanosecond * (0)
    public var readHeaderTimeout: Duration = Duration.nanosecond*(0)
    public var writeTimeout: Duration = Duration.nanosecond*(0)
    public var idleTimeout: Duration = Duration.nanosecond*(0)

    private var status: AtomicUInt8 = AtomicUInt8(H1Server.IS_CLOSED)
    private static let IS_CLOSED: UInt8 = 0
    private static let RUNNING: UInt8 = 1
    private static let CLOSING: UInt8 = 2

    protected var disableKeepAlives: Int32 = 0
    public var httpKeepAliveTimeout: Duration = Duration.second*(10)
    protected var onStart: ArrayList<(SocketServer)->Unit> = ArrayList<(SocketServer)->Unit>()
    protected var afterAccept: ArrayList<(SocketServer, Socket)-> Unit> = ArrayList<(SocketServer, Socket)-> Unit> ()
    protected var onShutdown: ArrayList<()-> Unit> = ArrayList<()-> Unit> ()

    protected let socketServerList: ArrayList<SockServer> = ArrayList<SockServer>()
    private   let socketServerListLock = ReentrantMutex()
    protected var isAddingSocketServerList: AtomicBool = AtomicBool(true)
    protected var readerList: ArrayList<HttpReader> = ArrayList<HttpReader>()
    private   let readerListLock = ReentrantMutex()
    protected var httpServerSuspend: AtomicBool = AtomicBool(false)

    public init(handler: Handler) {
        this.handler = handler
        spawn {
            var sleepTime = (Duration.millisecond*100).toNanoseconds()
            var allSleepTime = (Duration.millisecond *1000).toNanoseconds() * 10
            while(true) {
                var i: Int64 = 0
                while(i < allSleepTime) {
                    if (this.httpServerSuspend.load() || this.status.load() == 2 || this.status.load() == 1) {
                        return
                    }
                    sleep(Duration.nanosecond*sleepTime)
                    i += sleepTime
                }
                synchronized(this.socketServerListLock) {
                    if (!this.socketServerList.isEmpty()) {
                        this.socketServerList.removeIf({ss: SockServer => ss.isClosed()})
                    }
                }
                synchronized(this.readerListLock) {
                    if (!this.readerList.isEmpty()) {
                        this.readerList.removeIf({r: HttpReader => r.isClosed()})
                    }
                }
            }
        }
        this.status.store(H1Server.RUNNING)
    }

    public init(handler: Handler, cfg: TlsServerConfig) {
        this.handler = handler
        this.tlsCfg = Option<TlsServerConfig>.Some(cfg)
        spawn {
            var sleepTime = (Duration.millisecond*100).toNanoseconds()
            var allSleepTime = (Duration.millisecond * 1000).toNanoseconds() * 10
            while(true) {
                var i: Int64 = 0
                while(i < allSleepTime) {
                    if (this.httpServerSuspend.load() || this.status.load() == 2 || this.status.load() == 1) {
                        return
                    }
                    sleep(Duration.nanosecond*sleepTime)
                    i += sleepTime
                }
                synchronized(this.socketServerListLock) {
                    if (!this.socketServerList.isEmpty()) {
                        this.socketServerList.removeIf({ss: SockServer => ss.isClosed()})
                    }
                }
                synchronized(this.readerListLock) {
                    if (!this.readerList.isEmpty()) {
                        this.readerList.removeIf({r: HttpReader => r.isClosed()})
                    }
                }
            }
        }
        this.status.store(H1Server.RUNNING)
    }

    public func idleTimeoutFunc(): Duration {
        if (idleTimeout.toNanoseconds() != 0) {
            return idleTimeout
        }
        return readTimeout
    }

    public func readHeaderTimeoutFunc(): Duration {
        if (readHeaderTimeout.toNanoseconds() != 0) {
            return readHeaderTimeout
        }
        return readTimeout
    }

    public func close(): Unit {
        if (this.isClosed() || this.isClosing()) { return }
        this.status.store(H1Server.CLOSING)
        try {
            for (closeFunc in onShutdown) {
                closeFunc()
            }
        } finally {
            synchronized (this.socketServerListLock) {
                for (ss in this.socketServerList) {
                    ss.close()
                }
                this.socketServerList.clear()
            }
            synchronized (this.readerListLock) {
                for (r in this.readerList) {
                    r.close()
                }
                this.readerList.clear()
            }
            this.status.store(H1Server.IS_CLOSED)
            onShutdown.clear()
        }
    }

    public func suspend(): Unit {
        if (this.isClosed() || this.isClosing()) { 
            return
        }
        if (this.tlsEnabled()) {
            throw HttpException("Https server does not support suspension.")
        }
        if (this.httpServerSuspend.load()) {
            return
        }
        this.httpServerSuspend.store(true)
        synchronized (this.readerListLock) {
            for (r in this.readerList) {
                r.suspend()
            }
        }
        sleep(TIMEOUT_100ms)
        this.isAddingSocketServerList.store(false)
    }

    public func resume(): Unit {
        if (this.isClosed() || this.isClosing()) { 
            return
        }
        if (this.tlsEnabled()) {
            throw HttpException("Https server does not support suspension.")
        }
        if (!this.httpServerSuspend.load()) {
            return
        }
        this.httpServerSuspend.store(false)
        synchronized (this.readerListLock) {
            for (r in this.readerList) {
                r.resume()
                this.handle(r)
            }
        }
        synchronized (this.socketServerListLock) {
            for (s in this.socketServerList) {
                match(s) {
                    case SockServer.SocketS(server) =>
                        spawn { this.serve(server) }
                    case SockServer.TlsS(server) =>
                        throw HttpException("Https does not support suspension.")
                }
            }
        }
        this.startScheduledTask()
        this.isAddingSocketServerList.store(true)
    }

    public func isSuspended(): Bool {
        if (this.tlsEnabled()) {
            throw HttpException("Https does not support suspension.")
        }
        return this.httpServerSuspend.load()
    }

    public func tlsEnabled(): Bool {
        return match(this.tlsCfg) {
            case Some(v) => true
            case None => false
        }
    }

    public open func listenAndServe(): Unit {
        if (this.isClosed() || this.isClosing()) { 
            throw IllegalArgumentException("Server closed")
        }
        try {
            if (!this.tlsEnabled()) {
                var server = SocketServer(SocketNet.TCP, "127.0.0.1", port)
                this.serve(server)
            } else {
                match (this.tlsCfg) {
                    case Some(v) =>
                        var tlsServer = TlsSocketServer(SocketNet.TCP,"127.0.0.1", port, v)
                        this.serve(tlsServer)
                    case None =>
                        throw HttpException("The https server must have TlsServerConfig.")
                }
            }
        } catch (e: SocketException) {
            if (e.message.contains("10048: Unknown error")){
                throw Exception("Address already in use.")
            }
        } finally{
            this.close()
        }
    }

    public open func serve(listener: SocketServer): Unit {
        if (this.isClosed() || this.isClosing()) { 
            throw IllegalArgumentException("Server is closed")
        }
        if (this.tlsEnabled()) {
            throw HttpException("The server is http server, server function need param of TlsSocketServer type..")
        }
        if (this.isAddingSocketServerList.load()) {
            synchronized (socketServerListLock) {
                this.socketServerList.append(SockServer.SocketS(listener))
            }
        }
        for (f in this.onStart) {
            f(listener)
        }
        while (true) {
            if (this.isClosing() || this.isClosed()) { 
                break
            }
            sleep(Duration.nanosecond*100)
            var socket: Socket = try {
                listener.accept(TIMEOUT_100ms)
            } catch (e: SocketTimeoutException) {
                if (this.httpServerSuspend.load() || this.isClosing() || this.isClosed()) {
                    return
                } else {
                    continue
                }
            } catch (e: SocketException) {
                continue
            }
            try {
                if (this.isClosing() || this.isClosed()) { 
                    return
                }
                for (f in this.afterAccept) {
                    f(listener, socket)
                }
                var reader = HttpReader(SyncSockClient(socket))
                synchronized (this.readerListLock) {
                    this.readerList.append(reader)
                }
                this.handle(reader)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    public open func serve(listener: TlsSocketServer): Unit {
        if (this.isClosed() || this.isClosing()) { 
            throw IllegalArgumentException("Server is closed")
        }
        if (!this.tlsEnabled()) {
            throw HttpException("The server is http server, server function need param of TlsSocketServer type..")
        }
        if (this.isAddingSocketServerList.load()) {
            synchronized (socketServerListLock) {
                this.socketServerList.append(SockServer.TlsS(listener))
            }
        }
        for (f in this.onStart) {
            f(listener.socketServer)
        }
        while (true) {
            if (this.isClosing() || this.isClosed()) { 
                return
            }
            try {
                let tls = listener.accept()
                if (this.isClosing() || this.isClosed()) { 
                    return 
                }
                for (f in this.afterAccept) {
                    f(listener.socketServer, tls.socket)
                }
                var reader = HttpReader(SyncSockClient(tls))
                synchronized (this.readerListLock) {
                    this.readerList.append(reader)
                }
                this.handle(reader)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }


    public func registerOnShutdown (f: ()->Unit): Unit {
        if (this.isClosing() || this.isClosed()) {  return }
        onShutdown.append(f)
    }

    public func registerOnStart (f: (SocketServer)->Unit) {
        if (this.isClosing() || this.isClosed()) {  return }
        this.onStart.append(f)
    }

    public func registerAfterAccept(f : (SocketServer, Socket)-> Unit) {
        if (this.isClosing() || this.isClosed()) {  return }
        this.afterAccept.append(f)
    }

    protected func setKeepAlivesEnabled(v: Bool): Unit {
        if (v) {
            this.disableKeepAlives = 0
            return
        }
        this.disableKeepAlives = 1
    }

    protected open func handle(reader: HttpReader): Unit {
        if (reader.isClosed()) {
            return
        }
        spawn {
            let socket = reader.getSocket()
            try {
                if (!reader.isReadEnd()) {
                    reader.serverRun()
                }
                if (!reader.isReadEnd()) {
                    return
                }
                var (startLine, header, body, _):(String, Header, ByteArrayStream,ByteArrayStream) = reader.getData()
                var conn = H1Conn(this, socket)
                conn.serve(startLine, header, body)
                if (conn.httpVs == "HTTP/1.0") {
                    socket.close()
                } else if (conn.httpVs == "HTTP/1.1") {
                    if (conn.connection == "close") {
                        socket.close()
                    }
                }
            } catch(e: Exception) {
                socket.close()
                e.printStackTrace()
            } finally {
                reader.close()
            }
        }
    }

    protected func startScheduledTask() {
        spawn {
            var sleepTime = (Duration.millisecond*100).toNanoseconds()
            var allSleepTime = (Duration.millisecond *1000).toNanoseconds() * 10
            while(true) {
                var i: Int64 = 0
                while(i < allSleepTime) {
                    if (this.httpServerSuspend.load() || this.isClosing() || this.isClosed()) {
                        return
                    }
                    sleep(Duration.nanosecond*sleepTime)
                    i += sleepTime
                }
                synchronized(this.socketServerListLock) {
                    if (!this.socketServerList.isEmpty()) {
                        this.socketServerList.removeIf({ss: SockServer => ss.isClosed()})
                    }
                }
                synchronized(this.readerListLock) {
                    if (!this.readerList.isEmpty()) {
                        this.readerList.removeIf({r: HttpReader => r.isClosed()})
                    }
                }
            }
        }
    }

    protected func isClosed() {
        return this.status.load() == 0
    }

    protected func isClosing() {
        return this.status.load() == 2
    }
}

public open class H1Conn {
    protected var server: H1Server
    protected var socket: SyncSockClient
    protected var httpVs: String = ""
    protected var connection: String = ""
    protected var timer: Timer = Timer(start: Duration.second* (10), task: { =>})

    public init(server: H1Server, socket: SyncSockClient) {
        this.server = server
        this.socket = socket
    }

    protected func serve(startLine: String, header: Header, body: ByteArrayStream): Unit {
        var req: Request = Request(RequestMethod.GET, "/", body)
        req.header = header
        this.readRequest(req, startLine)
        if (!this.http1ServerSupportsRequest(req)) {
            throw Exception("unsupported protocol version")
        }
        var response = Http1Response(req, this.socket)
        server.handler.serveHTTP(response, req)
        response.writeFinished()
        var con: Option<String> = req.header.get("Connection")
        match(con) {
            case Some(value) => connection = value.trim()
            case _ => ()
        }
        //timer.reset(server.httpKeepAliveTimeout, { => this.socket.close() })
        timer = Timer(start: server.httpKeepAliveTimeout, task: { => this.socket.close() })
        return
    }

    protected func readRequest(req: Request, startLine: String) {
        var (method, requestURI, proto) = this.parseRequestLine(startLine)
        req.requestURI = requestURI

        match(RequestMethod.parse(method)){
            case Some(v) => ()
            case None => throw IllegalArgumentException("invalid method"+method+"\n")
        }

        httpVs = proto
        var httpVersion: (Int64, Int64, Bool) = this.parseHTTPVersion(proto)
        if(!httpVersion[2]) {
            throw IllegalArgumentException("malformed HTTP version"+"\n")
        }
        req.method = this.matchMethod(method)
        var rawurl: String = requestURI
        var justAuthority: Bool = (method == "CONNECT") && rawurl.startsWith("/")
        if (justAuthority) {
            if (!this.server.tlsEnabled()) {
                rawurl = "http://" + rawurl
            } else {
                rawurl = "https://" + rawurl
            }
        }
        req.url = URL.parse(rawurl)
        if (justAuthority) {
            //req.url.scheme = ""
        }
        // req.host = req.url.hostName+":"+req.url.port
        // if (req.host.isEmpty()) {
        //     req.host = req.header.get("Host").getOrThrow()
        // }
        fixPragmaCacheControl(req.header)
    }

    private func parseRequestLine(line: String):(String, String, String) {
        let arr: Array<String> = line.split(" ")
        var method: String = arr[0]
        var requestUri: String = arr[1]
        var proto: String = arr[2]
        return (method.trim(), requestUri.trim(), proto.trim())
    }

    private func parseHTTPVersion(vers: String): (Int64, Int64, Bool) {
         let big: Int64 = 1000000
        if (vers == "HTTP/1.1") {
            return (1, 1, true)
        } else if (vers == "HTTP/1.0") {
            return (1, 0, true)
        }
        if (!vers.startsWith("HTTP/")) {
            return (0, 0, false)
        }
        var index: Int64 = getIndex(vers, '.', true)
        if (index == -1) {
            return (0, 0, false)
        }
        var majorStr: String = vers.substring(5, index-5)
        var resultMajor: Option<Int64> = Int64.tryParse(majorStr)
        var major: Int64 = 0
        var minor: Int64 = 0
        var err = false
        match (resultMajor) {
            case Some(v) =>
                major = v
            case None =>
                err = true
        }
        if (err || major < 0 || major > big) {
            return (0, 0, false)
        }
        var minorStr: String = vers.substring(index + 1, (vers.size - index -1 ))
        var resultMinor: Option<Int64> = Int64.tryParse(minorStr)
        match (resultMinor) {
            case Some(v) =>
                minor = v
            case None =>
                err = true
        }
        if (err || major < 0 || major > big) {
            return (0, 0, false)
        }
        return (major, minor, true)
    }

    public func fixPragmaCacheControl(header: Header): Unit {
        var hp: Option<String> = header.get("Pragma")
        var result: String = match(hp) {
            case Some(v) => v
            case None => ""
        }
        if (result.size > 0 && result == "no-cache") {
            var presentcc: Option<String> = header.get("Cache-Control")
            match (presentcc) {
                case Some(v) => ()
                case None => header.set("Cache-Control", "no-cache")
            }
        }
    }


    private func http1ServerSupportsRequest(req: Request): Bool{
        if (req.protoMajor == 1 ){
            return true
        }
        if (req.protoMajor == 2 && req.protoMinor == 0 &&
            req.method.toString() == "PRI" && req.requestURI == "*") {
            return true
        }
        return false
    }

    private func matchMethod(method : String): RequestMethod {
        return match(method) {
            case "GET" => RequestMethod.GET
            case "HEAD" => RequestMethod.HEAD
            case "POST" => RequestMethod.POST
            case "PUT" => RequestMethod.PUT
            case "DELETE" => RequestMethod.DELETE
            case "CONNECT" => RequestMethod.CONNECT
            case "OPTIONS" => RequestMethod.OPTIONS
            case "PATCH" => RequestMethod.PATCH
            case "TRACE" => RequestMethod.TRACE
            case _ => throw Exception()
        }
    }
}

func getIndex(str: String, c: Char, b: Bool): Int64 {
    var l: Option<Int64>
    if (b) {
        l = str.indexOf(c)
    } else {
        l = str.lastIndexOf(c)
    }
    let index: Int64 = match(l) {
        case Some(x) => x
        case None => -1
    }
    return index
}