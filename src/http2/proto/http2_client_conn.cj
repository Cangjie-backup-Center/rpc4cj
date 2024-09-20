/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the xxxx class.
 */

package rpc4cj.http2.proto

internal import std.time.*
internal import std.math.*
internal import std.net.*
internal import std.collection.*
internal import net.tls.*
internal import std.os.posix.*
internal import rpc4cj.http2.buffer.*
internal import rpc4cj.http2.frame.*
internal import rpc4cj.http2.hpack.*
internal import rpc4cj.http2.http.*
internal import rpc4cj.http2.tcp.*
internal import rpc4cj.http2.exceptions.*
internal import std.sync.*
internal import std.runtime.*
internal import std.unicode.*
internal import std.fs.*
internal import net.http.*

/*
 * The preamble of the client sending connection is divided into three cases
 *   - After receiving the 101 response, the client sends the connection preamble
 *   - As the first batch of application data for TLS connection
 *   - If you know in advance that the server supports http/2, send it when the connection is established
 *   
 *   idle: Stream is not currently enabled
 *   open: Stream is currently in use
 *   closed: Stream has been used
 *   reserved(local): Local reservation, about to be used but not yet used
 *   reserved(remote): Remote reservation, about to be used but not used
 *   half closed(local): Local semi closed, about to close but not yet closed
 *   half closed(remote): Remote half closed, about to close but not yet closed
 *
 */

let defaultUserAgent = "cangjie-http-client/2.0"

let defaultRequestBytes = "PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n".toArray()

let PING = PingFrame(0, [0,0,0,0,0,0,0x04,0xd2])

let CLIENT_SETTING_FRAME_ARRAY: Array<Byte> = [0x00, 0x00, 0x24, 0x04, 0x00 , 0x00 , 0x00 , 0x00 , 0x00 , 0x00 , 0x01 , 0x00 , 0x00 , 0x10 , 0x00 , 0x00,
0x02, 0x00, 0x00, 0x00, 0x01 , 0x00 , 0x03 , 0x00 , 0x00 , 0x00 , 0x64 , 0x00 , 0x04 , 0x00 , 0x00 , 0xff, 0xff, 0x00, 0x05, 0x00, 0x00 , 0x40 , 0x00 , 0x00 , 0x06 , 0x00 , 0x10 , 0x01 , 0x40]
let CLIENT_WINDOWS_UPDATE_ARRAY : Array<Byte> = [0x00, 0x00 , 0x04 , 0x08 , 0x00 , 0x00 , 0x00 , 0x00 , 0x00 , 0x00 , 0x0f , 0x00 , 0x01]
/**
 * The class is H2ClientConn
 * @author liyanqing14
 * @since 0.29.3
 */
public open class H2ClientConn {
    static var muLock: ReentrantMutex = ReentrantMutex()
    protected var hts: H2Transport
    protected var nextStreamID: AtomicUInt32
    protected var closed: AtomicBool
    protected let streamMap: SyncMap<Int64, ?H2ClientStream>
    var connState: ConnectionState = IDLE
    protected let conn:   SyncSockClient
    protected var conf:   H2Config
    protected var encode: Encoder = Encoder.newEncoder()
    protected var decode: Decoder = Decoder.newDecode()
    protected var timeout_: ?DateTime = None
    protected let isPong: AtomicBool = AtomicBool(false)
    protected var isFirst: Bool = true
    public var isStream: Bool = false


    mut prop timeout: DateTime {
        get() {
            return timeout_.getOrThrow()
        }
        set(value) {
            timeout_ = value
        }
    }

    protected init(hts: H2Transport, conn: SyncSockClient, id: UInt32, cfg: H2Config) {
        this.hts = hts
        this.conn = conn
        this.nextStreamID = AtomicUInt32(id)
        this.conf = cfg
        this.streamMap = SyncMap<Int64, ?H2ClientStream>()
        this.closed = AtomicBool(false)
    }

    /**
     * The Function is createClientConn
     *
     * @param hts of H2Transport
     * @param conn of Socket
     * @param id of UInt32
     * @param mfs of UInt32
     * @param iws of UInt32
     * @param mcs of UInt32
     * @param pmhls of UInt64
     * @param streamMap of Map<UInt32,H2ClientStream>
     *
     * @return Type of H2ClientConn
     * @since 0.29.3
     */
    public static func createClientConn(hts: H2Transport, conn: SyncSockClient, id: UInt32, cfg: H2Config) : H2ClientConn {
        let hcc: H2ClientConn = H2ClientConn(hts, conn, id, cfg)
        hcc.conn.write(defaultRequestBytes)
        hcc.conn.write(CLIENT_SETTING_FRAME_ARRAY)
        hcc.conn.write(CLIENT_WINDOWS_UPDATE_ARRAY)
        hcc.timeout = DateTime.now()
        hcc.conn.write(PING)
        hcc.conn.flush()
        hcc.readLoop(H2ClientConnReadLoop(hcc, conn, cfg.MAX_CONCURRENT_STREAMS))
        return hcc
    }

    /**
     * The Function is createClientConn
     *
     * @param hts of H2Transport
     * @param conn of Socket
     *
     * @return Type of H2ClientConn
     * @since 0.29.3
     */
    public static func createClientConn(hts: H2Transport, conn: SyncSockClient) : H2ClientConn {
        return H2ClientConn.createClientConn(hts, conn, 1, H2Config())
    }

    /**
     * The Function is readLoop
     *
     * @since 0.29.3
     */
    func readLoop(loop: H2ClientConnReadLoop) {
        Timer.repeat(Duration.second *(15), Duration.second *(15), { =>
            if(!isPong.load()){
                try {
                    for ((_, stream) in this.streamMap) {
                        match (stream) {
                            case Some(v) => v.isEndStream.put(-1)
                            case None => ()
                        }
                    }
                    this.conn.writeAndFlush(GoAwayFrame(0, 10))
                    this.conn.close()
                    this.closed.store(true)
                    return
                } catch (e: SocketException) {
                    ()
                }
            }
            this.conn.writeAndFlush(PING)
            if (!this.isFirst) {
                this.timeout = DateTime.now()
            }
            this.isFirst = false
        })
        spawn {
            try {
                match(loop.run()) {
                    case Some(v) => this.conn.write(GoAwayFrame(0, v.value(), "Error frames that the server cannot process.".toArray()))
                    case None => ()
                }
                this.conn.flush()
                this.conn.close()
            } catch (e: SocketException) {
                ()
            }
            for ((_, stream) in this.streamMap) {
                match (stream) {
                    case Some(v) => v.isEndStream.put(-1)
                    case None => ()
                }
            }
            this.closed.store(true)
        }
    }

    protected open func clear () {
        spawn {
            for ((_, stream) in this.streamMap) {
                match(stream){
                    case Some(v) => v.clear()
                    case None => ()
                }
            }
            this.streamMap.clear()
            this.decode.clear()
            this.encode.clear()
            this.conn.close()
        }
    }

    public func closeSend(): Unit {
        synchronized(muLock) {
            let _ = this.nextStreamID
            var data = DataFrame(Int64(this.nextStreamID.load()), 1, ByteBuffer.allocate(0))
            this.conn.write(data)
            this.conn.flush()
        }
    }

    /**
     * The Function is doRequest
     *
     * @param req of H2Request
     *
     * @return Type of H2Response
     * @since 0.29.3
     */
    public func doRequest(req: H2Request): H2Response{
        synchronized(muLock) {
            if (this.isStream == true) {
                this.isStream = false
                this.nextStreamID.fetchAdd(2)
            }
            let id = Int64(this.nextStreamID.load())
            this.nextStreamID.fetchAdd(2)
            let h2Stream: H2ClientStream = H2ClientStream.newStream(id, this, req.body)
            h2Stream.doRequestHttp2(req)
            this.streamMap.put(id, Some(h2Stream))
            for (frame in h2Stream.getFrames()) {
                this.conn.write(frame)
            }
            this.conn.flush()
            if (h2Stream.isEndStream.poll() < 0) {
                throw Http2Exception("[doRequest]-error in response result.")
            }
            let resp = h2Stream.resp
            h2Stream.clear()
            this.streamMap.put(id, Option<H2ClientStream>.None)
            return resp
        }
    }

    public func doStreamRequest(req: H2Request){
        synchronized(muLock) {
            let id = this.nextStreamID
            this.nextStreamID.fetchAdd(2)
            var arr: Array<UInt8> = [0]
            var emptybody = ByteArrayStream()
            emptybody.write(arr)
            let h2Stream: H2ClientStream = H2ClientStream.newStream(Int64(id.load()), this, emptybody)
            h2Stream.writeStreamRequest(req)
            for (frame in h2Stream.getFrames()) {
                this.conn.write(frame)
            }
            this.streamMap.put(Int64(id.load()), h2Stream)
        }
    }
    public func sendStreamMsg(msg: Array<UInt8>){
        synchronized(muLock) {
            var data = DataFrame(Int64(this.nextStreamID.load()), 0, ByteBuffer.wrap(msg))
            this.conn.write(data)
            this.conn.flush()
        }
    }

    public func closeAndRecv(): H2Response{
        synchronized(muLock) {
            let id = this.nextStreamID
            var data = DataFrame(Int64(this.nextStreamID.load()), 1, ByteBuffer.allocate(0))
            this.conn.write(data)
            this.conn.flush()
            var h2Stream = this.streamMap.get(Int64(id.load())).getOrThrow().getOrThrow()
            while (h2Stream.resp.endStream != true) {}
            let resp = h2Stream.resp
            h2Stream.clear()
            this.streamMap.put(Int64(id.load()), Option<H2ClientStream>.None)
            return resp
        }
    }

    public func recv(): H2Response {
        synchronized(muLock) {
            this.isStream = true
            let id = this.nextStreamID
            var h2Stream = this.streamMap.get(Int64(id.load())).getOrThrow().getOrThrow()
            return h2Stream.resp
        }
    }

    public func finish(): Unit {
        synchronized(muLock) {
            let id = Int64(this.nextStreamID.load())
            var h2Stream = this.streamMap.get(id).getOrThrow().getOrThrow()
            if (h2Stream.resp.endStream != true) {
                throw Http2Exception("[finish]-error in response result.")
            }
            h2Stream.clear()
            this.streamMap.put(id, Option<H2ClientStream>.None)
        }
    }
}

/*
 * The key to realize multiplexing
 * 1. The sender can send multiple stream messages concurrently
 * 2. The implementation of the receiving end can concurrently assemble messages based on this
 * 3. Freems in the same stream must be ordered
 * 4. SETTING_MAX_CONCURRECT_STREAMS: Control the number of concurrent streamMap
 *
 * Start a new thread to process and accept the byte stream of the opposite end,
 * Flow state constraints
 * 1. The newly created stream ID must be greater than the established stream ID with the status of opened and reserved
 * 2. When sending on a newly established stream, the established stream in idle state must be closed to cloesd
 * 3. The stream ID cannot be reused. When the long connection is exhausted, the connection must be closed and re established

SETTINGS frame Correct handling and exception handling
flags:
  ACK:  SETTINGS: Processing order must be in the order of sending.Once all the values have been processed, the receiver must send a settings containing an ACK. The sender can continue sending after that.
 
Abnormal condition:
 一、SETTINGS: It is for the global connection, so the stream ID must be 0, or a protocol will be thrown_ Error error.
 二、SETTINGS: It will affect the connection status. An incomplete or erroneous settings must be regarded as an error and a protocol will be thrown_ ERROR.
 三、SETTINGS: If the length exceeds 6 bytes, a frame will be thrown_ SIZE_ ERROR
 四、If settings_ ENABLE_ Push is set to 1, but the server sent a push_ Promise, the protocol will be thrown_ ERROR
 五、If settings_ INITIAL_ WINDOW_ Size: if it exceeds 2^31-1, flow will be thrown_ CONTROL_ ERROR
 六、If settings is sent but no ack is received, settings will be thrown_ TIMEOUT
 */


/**
 * The class is H2ClientConnReadLoop
 * @author liyanqing14
 * @since 0.29.3
 */
open class H2ClientConnReadLoop {
    protected var cc: H2ClientConn
    private var socket: SyncSockClient
    private var hpackdecode: Decoder
    private var frist: Bool = true

    private let lock = ReentrantMutex()
    private var errCode: ?ErrorCodes = None
    public mut prop errorCode: ?ErrorCodes {
        get() {
            synchronized(lock) {
                return this.errCode
            }
        }
        set (value) {
            synchronized(lock) {
                match (value) {
                    case Some(_) => this.errCode = value
                    case None => ()
                }
            }
        }
    }

    prop isNoError: Bool {
        get() {
            match (this.errCode) {
                case Some(_) => false
                case None => true
            }
        }
    }

    /**
     * The Function is init constructor
     *
     * @param cc of ?H2ClientConn
     * @param s of ?Socket
     * @since 0.29.3
     */
    public init (cc: H2ClientConn, s: SyncSockClient, mcs: Int64) {
        this.cc = cc
        this.socket = s
        this.hpackdecode = Decoder.newDecode(mcs)
    }

    /**
     * The Function is run
     *
     * @return Type of ?ErrorCodes
     * @since 0.29.3
     */
    public func run(): ?ErrorCodes {
        let framedecode = FramesDecoder(doProcessFrames)
        try {
            while (!this.cc.closed.load() && this.isNoError) {
                let connReadArray: Array<UInt8> = Array<UInt8>(1024, repeat: 0)
                let length = this.socket.read(connReadArray)
                if (length == 0) {
                    continue
                }
                framedecode.decode(ByteBuffer.wrap(connReadArray, 0, length))
            }
            return errorCode
        } catch (e: SocketException) {
            return NO_ERROR
        } catch (e: Exception) {
            return PROTOCOL_ERROR
        }
    }

    func doProcessFrames(frame: Http2Frame) {
        try {
            match (frame.TYPE) {
                case 0x06 => processPing((frame as PingFrame).getOrThrow())
                case 0x04 => processSettings((frame as SettingsFrame).getOrThrow())
                case 0x07 => processGoAway((frame as GoAwayFrame).getOrThrow())
                case 0x01 => processHeaders((frame as HeadersFrame).getOrThrow())
                case 0x00 => processData((frame as DataFrame).getOrThrow())
                case 0x08 => processWindowUpdate((frame as WindowUpdateFrame).getOrThrow())
                case 0x05 => processPushered((frame as PushPromiseFrame).getOrThrow())
                case _ => this.errorCode = PROTOCOL_ERROR
            }
        } catch(e: Exception){
            this.errorCode = PROTOCOL_ERROR
        }
    }

    func processPushered(pushed: PushPromiseFrame): Unit {
        let stream = H2ClientStream(pushed.promisedStream, this.cc, ByteArrayStream())
        stream.isPushed.store(false)
        try {
            var isPath = false
            var isMethod = false
            for (da in pushed.headerBlocks) {
                let arr = this.cc.decode.decode(ByteBufferToArray(da))
                for (headerField in arr ) {
                    if (headerField.name == ":path") {
                        let path = Path(getcwd()).join(headerField.value)
                        stream.pushedFile = File(path, CreateOrTruncate(true))
                        isPath = true
                    }
                    if (headerField.name == ":method") {
                        match (headerField.value) {
                            case "HEAD" | "Head" =>
                                stream.req = H2Request(HEAD, "")
                                isMethod = true
                            case "GET" | "Get" =>
                                stream.req = H2Request(GET, "")
                                isMethod = true
                            case _ => ()
                        }
                    }
                }
            }
            if (!isPath || !isMethod) {
                this.errorCode = PROTOCOL_ERROR
            }
        } catch (e: Exception) {
            this.errorCode = PROTOCOL_ERROR
        }
    }

    func processWindowUpdate(WindowUpdate: WindowUpdateFrame): Unit {
        spawn{
            this.cc.conf.INITIAL_WINDOW_SIZE = WindowUpdate.update
        }
    }

    func processHeaders(header: HeadersFrame): Unit {
        let stream = this.cc.streamMap[header.streamid].getOrThrow()
        try {
            if (this.cc.isStream) {
                stream.resp.appendStreamHeader(header)
                if (header.endHeaders()) {
                    stream.rawCreateStreamResponse()
                }
                return
            } else {
                stream.resp.appendHeader(header)
            }
            if ((header.flags & 1) == 1) {
                stream.rawCreatResponse()
                spawn {
                    if (!stream.isPushed.load()) {
                        stream.isPushedStream.poll()
                    }
                    stream.isEndStream.put(1)
                }
            }
        } catch (e: Exception) {
            stream.isEndStream.put(-1)
            this.errorCode = PROTOCOL_ERROR
        }
    }

    func processData(data: DataFrame): Unit {
        let stream = this.cc.streamMap[data.streamid].getOrThrow()
        try {
            if (this.cc.isStream) {
                stream.resp.appendStreamData(data)
                return
            } else {
                stream.resp.appendData(data)
            }
            if (data.streamid % 2 == 0) {
                if ((data.flags & 0) == 0) {
                    let bytes = ArrayList<Byte>()
                    for (da in data.data) {
                        bytes.appendAll(ByteBufferToArray(da))
                    }
                    stream.pushedFile.getOrThrow().write(unsafe { bytes.getRawArray()[0..bytes.size] })
                    stream.isPushedStream.put(1)
                }
            } else if ((data.flags & 1) == 1) {
                stream.rawCreatResponse()
                spawn {
                    if (!stream.isPushed.load()) {
                        stream.isPushedStream.poll()
                    }
                    stream.isEndStream.put(1)
                }
            }
        } catch (e: Exception) {
            stream.isEndStream.put(-1)
            this.errorCode = PROTOCOL_ERROR
        }
    }

    /*
     * GOAWAY frames apply to connections, not specific streamMap.
     * The endpoint must treat GOAWAY frames with stream identifiers other than 0x0 as PROTOCOL_ ERROR type connection error (Section 5.4.1).
     */
    func processGoAway(goaway: GoAwayFrame): Unit {
        spawn {
            try {
                if (goaway.flags != 0x0) {
                    this.errorCode = PROTOCOL_ERROR
                }
                this.cc.connState = CLOSE
            } catch (e: Exception) {
                this.errorCode = PROTOCOL_ERROR
            }
        }
    }

    /**
     * The Function is processPing
     *
     * @param ping of Http2Frame
     * @param data of Array<UInt8>
     *
     * @return Type of ?ErrorCodes
     * @since 0.29.3
     */
    func processPing(ping: PingFrame): Unit {
        spawn {
            try {
                if (ping.flags != 1) {
                    ping.flags = 1
                    this.cc.conn.write(ping)
                } else {
                    let timeDifference = DateTime.now() - this.cc.timeout
                    this.cc.timeout = DateTime.now()
                    if(timeDifference.toSeconds() > 15) {// timeout
                        this.errCode = CONNECT_ERROR
                        return
                    }
                    this.cc.isPong.store(true)
                }
            } catch (e: Exception) {
//                e.printStackTrace()
                this.errCode = PROTOCOL_ERROR
            }
        }
    }

    /**
     * The Function is processSettings
     *
     * @param settings of Http2Frame
     * @param data of Array<UInt8>
     *
     * @return Type of ?ErrorCodes
     * @since 0.29.3
     */
    func processSettings(settings: SettingsFrame): Unit {
        try{
            if (settings.length % 6 != 0 && settings.TYPE != 0x4) {
                this.errCode = PROTOCOL_ERROR
                return
            }
            if (settings.flags != 0x0) {
                return   // 对端发起的回应ACK
            }
            for (i in 1..=6){ // getParameter
                match (settings[i]) {
                    case Some(v) => this.cc.conf[i] = v
                    case None => ()
                }
            }
            this.cc.conn.writeAndFlush(SettingsFrame(1))
            // this.cc.connState = nextConnState(this.cc.connState, ConnConf.RECV_SETTINGS)
        } catch (e: Exception) {
            this.errCode = PROTOCOL_ERROR
        }
    }
}
