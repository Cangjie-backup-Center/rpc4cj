/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the ServerConfig class and Stream class.
 */
package transport

let streamActive: UInt32 = 0
let streamWriteDone: UInt32 = 1
let streamReadDone: UInt32 = 2
let streamDone: UInt32 = 3

let reachable: Int64 = 0
let closing: Int64 = 1
let draining: Int64 = 2


/**
 * Contains all configurations for establishing server transfers.
 * @author lipei
 * @since 0.32.5
 */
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

    /**
     * The Function is init constructor
     *
     * @param maxStreams of UInt32, and the Default value is 0
     * @param connectionTimeout of Duration, and the Default value is Duration.second()
     * @param inTapHandle of ServerInHandle, and the Default value is ServerInHandle()
     * @param statsHandlers of ArrayList<GrpcHandler>, and the Default value is ArrayList<GrpcHandler>()
     * @param keepaliveParams of ServerParameters, and the Default value is ServerParameters()
     * @param keepalivePolicy of EnforcementPolicy, and the Default value is EnforcementPolicy()
     * @param initialWindowSize of Int32, and the Default value is 0
     * @param initialConnWindowSize of Int32, and the Default value is 0
     * @param writeBufferSize of Int64, and the Default value is 0
     * @param readBufferSize of Int64, and the Default value is 0
     * @param maxHeaderListSize of UInt32, and the Default value is 0
     * @param headerTableSize of UInt32, and the Default value is 0
     * @since 0.32.5
     */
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

/**
 * The class is RecvBuffer
 * @author lipei
 * @since 0.32.5
 */
public class RecvBuffer {
    protected let mu: ReentrantMutex = ReentrantMutex()//sync.Mutex
    //TODO: Change to Blocking Queue. SyncQueue<RecvMsg> is wrong.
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

public class RecvBufferReader <: InputStream {
    protected var closeStream: (GrpcError) -> Unit = defaultErrorToUnit
    protected var recv: RecvBuffer = RecvBuffer()

    protected var last: ByteArrayStream = ByteArrayStream(1024)
    protected var err: GrpcError = NULL_ERR
    protected var freeBuffer: (ByteArrayStream) -> Unit

    public init(closeStream!: (GrpcError) -> Unit = defaultErrorToUnit,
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
public class TransportReader <: InputStream {
    protected var reader: InputStream

    protected var windowHandler: (Int64) -> Unit = defaultInt64ToUnit
    protected var err: GrpcError = NULL_ERR

    public init(reader!: InputStream,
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


/**
 * The class is Stream inherited from InputStream.
 * Streams represent RPCs in the transport layer.
 * @author lipei
 * @since 0.32.5
 */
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

    private let hdrMu: ReentrantMutex = ReentrantMutex()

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

    /**
     * The Function is init constructor
     *
     * @param id of UInt32, and the Default value is 0
     * @param method of String, and the Default value is ""
     * @param recvCompress of String, and the Default value is ""
     * @param st of ?ServerTransport, and the Default value is None
     * @param fc of InFlow, and the Default value is NULL_INFLOW
     * @param contentSubtype of String, and the Default value is ""
     * @param isNone of Bool, and the Default value is false
     * @since 0.32.5
     */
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

    /**
     * The Function is read
     *
     * @param data of Array<Byte>
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func read(data: Array<Byte>): Int64 {
        if (this.trReader.length == 0) {
            //TODO: Replace this loop with the characteristics of the blocking queue.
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

    public prop let length: Int64 {
        get(){ return -1 }
    }

    protected func compareAndSwapState(oldState: UInt32, newState: UInt32): Bool {
        return this.state.compareAndSwap(oldState, newState)
    }

    /**
     * The Function is write
     *
     * @param rMsg of RecvMsg
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    public func write(rMsg: RecvMsg): Unit {
        this.buf.put(rMsg)
    }

    /**
     * Trailer returns cached trailer metadata.
     * Note that if it is not called after the completion of the entire flow, it may only return an empty MD. client.
     * It can only read safely if io.EOF is returned from reading or writing after the stream ends.
     *
     * @return Type of HashMap<String, Array<String>>
     * @since 0.32.5
     */
    public func getTrailer(): HashMap<String, Array<String>> {
        return this.trailer.clone()
    }

    /**
     * The Function is getContentSubtype
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func getContentSubtype(): String {
        return this.contentSubtype
    }

    /**
     * The Function is getMethod
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func getMethod(): String {
        return this.method
    }

    /**
     * Status Returns the status received from the server.
     * The state can be safely read only after the end of the stream, that is, after the completion of shutdown().
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public func getStatus(): GrpcError {
        return this.status
    }

    /**
     * Set header metadata. This can be called multiple. Server side only.
     * This should not be called in parallel with other data writes.
     *
     * @param md of HashMap<String,Array<String>>
     *
     * @return Type of GrpcError
     * @since 0.32.5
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

    /**
     * Send the given header metadata.
     * The given metadata is combined with any metadata set by calling setheader before,
     * and then written to the transport stream.
     *
     * @param md of HashMap<String,Array<String>>
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public open func sendHeader(md: HashMap<String, Array<String>>): GrpcError {
        return this.st.getOrThrow().writeHeader(this, md)
    }

    /**
     * Sets the tail metadata that the server will send with RPC status.
     * This can be called multiple times. Server side only.
     * This should not be called in parallel with other data writes.
     *
     * @param md of HashMap<String,Array<String>>
     *
     * @return Type of GrpcError
     * @since 0.32.5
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

    /**
     * Returns the compression algorithm applied to inbound messages.
     * An empty string if compression is not applied.
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func getRecvCompress(): String {
        return this.recvCompress
    }

    //Update headerSent. If it is set, return true. It is only valid on the server side.
    protected func updateHeaderSent(): Bool {
        return this.headerSent.swap(1) == 1
    }

    /**
     * The Function is swapState
     *
     * @param st of UInt32
     *
     * @return Type of UInt32
     * @since 0.32.5
     */
    public func swapState(st: UInt32): UInt32 {
        return this.state.swap(st)
    }
    
    public func headerAddMD(md: HashMap<String, Array<String>>): Unit {
        synchronized(this.hdrMu) {
            if (md.size > 0) {
                if (this.header.size > 0) {
                    join(this.header, md)
                } else {
                    this.header = md
                }
            }
        }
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