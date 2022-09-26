
package transport

let streamActive: UInt32 = 0
let streamWriteDone: UInt32 = 1
let streamReadDone: UInt32 = 2
let streamDone: UInt32 = 3

let reachable: Int64 = 0
let closing: Int64 = 1
let draining: Int64 = 2

//Contains all configurations for establishing server transfers.
public class ServerConfig {
    public var maxStreams            : UInt32 = 0
    public var connectionTimeout     : Duration = Duration.second()

    public var inTapHandle           : ServerInHandle = ServerInHandle()
    public var statsHandlers         : ArrayList<GrpcHandler> = ArrayList<GrpcHandler>()
    public var keepaliveParams       : ServerParameters = ServerParameters()
    public var keepalivePolicy       : EnforcementPolicy = EnforcementPolicy()
    public var initialWindowSize     : Int32 = 0
    public var initialConnWindowSize : Int32 = 0
    public var writeBufferSize       : Int64 = 0
    public var readBufferSize        : Int64 = 0
    public var maxHeaderListSize     : UInt32 = 0
    public var headerTableSize       : UInt32 = 0

    public init(
                maxStreams            !: UInt32 = 0,
                connectionTimeout     !: Duration = Duration.second(),
                inTapHandle           !: ServerInHandle = ServerInHandle(),
                statsHandlers         !: ArrayList<GrpcHandler> = ArrayList<GrpcHandler>(),
                keepaliveParams       !: ServerParameters = ServerParameters(),
                keepalivePolicy       !: EnforcementPolicy = EnforcementPolicy(),
                initialWindowSize     !: Int32 = 0,
                initialConnWindowSize !: Int32 = 0,
                writeBufferSize       !: Int64 = 0,
                readBufferSize        !: Int64 = 0,
                maxHeaderListSize     !: UInt32 = 0,
                headerTableSize       !: UInt32 = 0){
        this.maxStreams            = maxStreams
        this.connectionTimeout     = connectionTimeout
        this.inTapHandle           = inTapHandle
        this.statsHandlers         = statsHandlers
        this.keepaliveParams       = keepaliveParams
        this.keepalivePolicy       = keepalivePolicy
        this.initialWindowSize     = initialWindowSize
        this.initialConnWindowSize = initialConnWindowSize
        this.writeBufferSize       = writeBufferSize
        this.readBufferSize        = readBufferSize
        this.maxHeaderListSize     = maxHeaderListSize
        this.headerTableSize       = headerTableSize
    }
}

/*
 * Represents a message received from a transmission.
 * All transport protocol specific information has been deleted.
 */
public class RecvMsg {

    protected var buffer: ByteArrayStream
    protected var err: GrpcError

    public init(buffer!: ByteArrayStream = ByteArrayStream(), err!: GrpcError = NULL_ERR) {
        this.buffer = buffer
        this.err = err
    }
}

public class RecvBuffer {
    protected let mu: ReentrantMutex = ReentrantMutex()//sync.Mutex
    //TODO: 改为阻塞式队列
    public var backlog: ArrayList<RecvMsg> = ArrayList<RecvMsg>()
    protected var err: GrpcError = NULL_ERR

    public init() {}

    public func put(rMsg: RecvMsg): Unit {
        synchronized(this.mu) {
            if (!this.err.isNull()) {
                return
            }
            this.err = rMsg.err
            this.backlog.append(rMsg)
        }
    }
}

class RecvBufferReader <: InputStream {
    protected var closeStream: (GrpcError) -> Unit = defaultErrorToUnit
    protected var recv: RecvBuffer = RecvBuffer()

    protected var last: ByteArrayStream = ByteArrayStream(1024)
    protected var err: GrpcError = NULL_ERR
    protected var freeBuffer: (ByteArrayStream) -> Unit

    init(closeStream!: (GrpcError) -> Unit = defaultErrorToUnit,
            recv!: RecvBuffer = RecvBuffer(),
            last!: ByteArrayStream = ByteArrayStream(1024),
            err!: GrpcError = NULL_ERR,
            freeBuffer!: (ByteArrayStream) -> Unit = defaultByteArrayStreamToUnit) {
        this.closeStream = closeStream
        this.recv = recv
        this.last = last
        this.err = err
        this.freeBuffer = freeBuffer
    }

    public func read(buffer: Array<Byte>): Int64 {
        return -1
    }

    public prop let length: Int64 {
        get(){ return -1 }
    }
}

/*
 * All data available for this stream is read from the transmission and passed to the decoder,
 * which converts it into a gRPC message flow.
 * When the stream ends, the error is io EOF;
 * If the flow is interrupted, it is another non-zero error.
 */
class TransportReader <: InputStream {
    protected var reader: InputStream

    protected var windowHandler: (Int64) -> Unit = defaultInt64ToUnit
    protected var err: GrpcError = NULL_ERR

    init(reader!: InputStream,
            windowHandler!: (Int64) -> Unit = defaultInt64ToUnit,
            err!: GrpcError = NULL_ERR){
        this.reader = reader
        this.windowHandler = windowHandler
        this.err = err
    }

    public func read(buffer: Array<Byte>): Int64 {
        return -1
    }

    public prop let length: Int64 {
        get(){ return -1 }
    }
}


//Streams represent RPCs in the transport layer.
public open class Stream <: InputStream {
    protected var id: UInt32 = 0

    protected var st: ?ServerTransport = None

    protected var ct: Http2Client = Http2Client()

    protected var cancel: () -> Unit = defaultUnitToUnit

    //Associated RPC methods for streams
    protected var method       : String = ""
    protected var recvCompress : String = ""
    protected var sendCompress : String = ""

    protected var buf          : RecvBuffer = RecvBuffer()
    protected var trReader     : InputStream = ByteArrayStream()
    protected var fc           : InFlow = NULL_INFLOW
    protected var wq           : WriteQuota = NULL_WRITEQUOTA

    //Callbacks to indicate the application's intent to read data. This is used to adjust the flow control, if required.
    protected var requestRead: (Int64) -> Unit = defaultInt64ToUnit

    //Set when headerChan is closed. Used to avoid closing headerChan multiple times.
    protected var headerChanClosed: UInt32 = 0

    /*
     * Indicates whether a valid header was received.
     * It is meaningful only after headerChan is closed (waitOnHeader() is always called before reading its value.
     * Invalid on server side.
     */
    protected var headerValid: Bool = false

    protected let hdrMu: ReentrantMutex = ReentrantMutex()

    /*
     * On the client side, the header saves the received header metadata.
     * On the server side, the header maintains the header set by SetHeader ().
     * After calling t.WriteHeader(), the complete header will be merged into this file.
     */
    protected var header: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    protected var trailer: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    protected var noHeaders: Bool = false

    //On the server side, headerSent is automatically set to 1 when sending headers.
    protected var headerSent: AtomicUInt32 = AtomicUInt32(0)

    protected var state: AtomicUInt32 = AtomicUInt32(0)

    //On the client side, it is a status error received from the server. On the server side, it is unused.
    protected var status: GrpcError = NULL_ERR

    //Indicates whether any bytes are received on this stream
    protected var bytesReceived: UInt32 = 0
    //If the server sends a reject stream or a GOAWAY containing this stream, set
    protected var unprocessed: UInt32 = 0

    //The content subtype of the request. This must be lowercase, otherwise the behavior is undefined.
    protected var contentSubtype: String = ""

    protected var isNone: Bool = false

    public var hasUnsavedDataFrame: Bool = false

    public init(isNone: Bool) {
        this.isNone = true
    }

    public init(id!: UInt32 = 0,
                method! : String = "",
                recvCompress! : String = "",
                st!: ?ServerTransport = None,
                fc!: InFlow = NULL_INFLOW,
                contentSubtype!: String = "",
                isNone!: Bool = false) {
        this.id = id
        this.method = method
        this.recvCompress = recvCompress
        this.st = st
        this.fc = fc
        this.contentSubtype = contentSubtype
        this.isNone = isNone
    }

    public func isNull(): Bool {
        return this.isNone
    }

    public func read(data: Array<Byte>): Int64 {
        if (this.trReader.length == 0) {
            while(true){
                if(!this.hasUnsavedDataFrame) { break }
            }
            for (rm in this.buf.backlog) {
                let arr: Array<Byte> = rm.buffer.readToEnd()
                (this.trReader as ByteArrayStream).getOrThrow().write(arr)
            }
        }
        let num: Int64 = this.trReader.read(data)
        return num
    }

    public func getReadLength(): Int64 {
        var sum: Int64 = 0
        for (rm in this.buf.backlog) {
            sum += rm.buffer.length
        }
        return sum
    }

    public prop let length: Int64 {
        get(){ return -1 }
    }

    protected func compareAndSwapState(oldState: UInt32, newState: UInt32): Bool {
        return this.state.compareAndSwap(oldState, newState)
    }

    public func write(rMsg: RecvMsg): Unit {
        this.buf.put(rMsg)
    }

    /*
     * Trailer returns cached trailer metadata.
     * Note that if it is not called after the completion of the entire flow, it may only return an empty MD. client.
     * It can only read safely if io.EOF is returned from reading or writing after the stream ends.
     */
    public func getTrailer(): HashMap<String, Array<String>> {
        return this.trailer.clone()
    }

    public func getContentSubtype(): String {
        return this.contentSubtype
    }

    public func getMethod(): String {
        return this.method
    }

    /*
     * Status Returns the status received from the server.
     * The state can be safely read only after the end of the stream, that is, after the completion of shutdown().
     */
    public func getStatus(): GrpcError {
        return this.status
    }

    /*
     * Set header metadata. This can be called multiple. Server side only.
     * This should not be called in parallel with other data writes.
     */
    public open func setHeader(md: HashMap<String, Array<String>>): GrpcError {
        if (md.size == 0) {
            return NULL_ERR
        }
        if (isHeaderSent() || getState() == streamDone) {
            return ErrIllegalHeaderWrite
        }
        synchronized(this.hdrMu) {
            join(this.header, md)
        }
        return NULL_ERR
    }

    /*
     * Send the given header metadata.
     * The given metadata is combined with any metadata set by calling setheader before,
     * and then written to the transport stream.
     */
    public open func sendHeader(md: HashMap<String, Array<String>>): GrpcError {
        return this.st.getOrThrow().writeHeader(this, md)
    }

    /*
     * Sets the tail metadata that the server will send with RPC status.
     * This can be called multiple times. Server side only.
     * This should not be called in parallel with other data writes.
     */
    public open func setTrailer(md: HashMap<String, Array<String>>): GrpcError {
        if (md.size == 0) {
            return NULL_ERR
        }
        if (this.getState() == streamDone) {
            return ErrIllegalHeaderWrite
        }
        synchronized(this.hdrMu) {
            join(this.trailer, md)
        }
        return NULL_ERR
    }

    //Valid only on the server side.
    protected func isHeaderSent(): Bool {
        return this.headerSent.load() == 1
    }

    protected func getState(): UInt32 {
        return this.state.load()
    }

    /*
     * Returns the compression algorithm applied to inbound messages.
     * An empty string if compression is not applied.
     */
    public func getRecvCompress(): String {
        return this.recvCompress
    }

    //Update headerSent. If it is set, return true. It is only valid on the server side.
    protected func updateHeaderSent(): Bool {
        return this.headerSent.swap(1) == 1
    }

    public func swapState(st: UInt32): UInt32 {
        return this.state.swap(st)
    }
}

class ChannelzData {
    protected var kpCount: Int64 = 0

    //The number of flows that have started, including those that have completed.
    protected var streamsStarted: AtomicInt64 = AtomicInt64(0)

    /*
     * Client: The number of streams successfully ended by receiving EoS bit set frames from the server.
     * Server side: The number of streams successfully ended by sending frames with the EoS bit set.
     */
    protected var streamsSucceeded: AtomicInt64 = AtomicInt64(0)

    protected var streamsFailed: AtomicInt64 = AtomicInt64(0)

    /*
     * Stores the timestamp of the last stream created.
     * It is of int64 type instead of time time, because the cost of atomic update time is higher.
     * The time variable is greater than the int64 variable.
     * The same is true for LastMsgEntTime and LastMscGrecTime.
     */
    protected var lastStreamCreatedTime: AtomicInt64 = AtomicInt64(0)

    protected var msgSent: AtomicInt64 = AtomicInt64(0)
    protected var msgRecv: AtomicInt64 = AtomicInt64(0)
    protected var lastMsgSentTime: AtomicInt64 = AtomicInt64(0)
    protected var lastMsgRecvTime: AtomicInt64 = AtomicInt64(0)
}