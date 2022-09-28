package grpc

public class ServerOptions {
    protected var codec                 :BaseCodec = BaseCodec()
    protected var unaryInt              :Option<UnaryServerInterceptor> = None
    protected var streamInt             :Option<StreamServerInterceptor> = None
    protected var chainUnaryInts        :ArrayList<UnaryServerInterceptor> = ArrayList<UnaryServerInterceptor>()
    protected var chainStreamInts       :ArrayList<StreamServerInterceptor> = ArrayList<StreamServerInterceptor>()
    protected var inTapHandle           :ServerInHandle = ServerInHandle()
    protected var statsHandlers         :ArrayList<GrpcHandler> = ArrayList<GrpcHandler>()
    protected var maxConcurrentStreams  :UInt32 = 0
    protected var maxReceiveMessageSize :Int64 = 0
    protected var maxSendMessageSize    :Int64 = 0
    protected var unknownStreamDesc     :StreamDesc = StreamDesc(isNone: true)
    protected var keepaliveParams       :ServerParameters = ServerParameters()
    protected var keepalivePolicy       :EnforcementPolicy = EnforcementPolicy()
    protected var initialWindowSize     :Int32 = 0
    protected var initialConnWindowSize :Int32 = 0
    protected var writeBufferSize       :Int64 = 0
    protected var readBufferSize        :Int64 = 0
    protected var connectionTimeout     :Duration = Duration.second()
    protected var maxHeaderListSize     :UInt32 = 0
    protected var headerTableSize       :UInt32 = 0
    protected var numServerWorkers      :UInt32 = 0

    public init(
        codec                 !:BaseCodec = BaseCodec(),
        unaryInt              !:Option<UnaryServerInterceptor> = None,
        streamInt             !:Option<StreamServerInterceptor> = None,
        chainUnaryInts        !:ArrayList<UnaryServerInterceptor> = ArrayList<UnaryServerInterceptor>(),
        chainStreamInts       !:ArrayList<StreamServerInterceptor> = ArrayList<StreamServerInterceptor>(),
        inTapHandle           !:ServerInHandle = ServerInHandle(),
        statsHandlers         !:ArrayList<GrpcHandler> = ArrayList<GrpcHandler>(),
        maxConcurrentStreams  !:UInt32 = 0,
        maxReceiveMessageSize !:Int64 = defaultServerMaxReceiveMessageSize,
        maxSendMessageSize    !:Int64 = defaultServerMaxSendMessageSize,
        unknownStreamDesc     !:StreamDesc = StreamDesc(isNone: true),
        keepaliveParams       !:ServerParameters = ServerParameters(),
        keepalivePolicy       !:EnforcementPolicy = EnforcementPolicy(),
        initialWindowSize     !:Int32 = 0,
        initialConnWindowSize !:Int32 = 0,
        writeBufferSize       !:Int64 = defaultWriteBufSize,
        readBufferSize        !:Int64 = defaultReadBufSize,
        connectionTimeout     !:Duration = Duration.second(120),
        maxHeaderListSize     !:UInt32 = 0,
        headerTableSize       !:UInt32 = 0,
        numServerWorkers      !:UInt32 = 0
    ) {
        this.codec                 = codec
        this.unaryInt              = unaryInt
        this.streamInt             = streamInt
        this.chainUnaryInts        = chainUnaryInts
        this.chainStreamInts       = chainStreamInts
        this.inTapHandle           = inTapHandle
        this.statsHandlers         = statsHandlers
        this.maxConcurrentStreams  = maxConcurrentStreams
        this.maxReceiveMessageSize = maxReceiveMessageSize
        this.maxSendMessageSize    = maxSendMessageSize
        this.unknownStreamDesc     = unknownStreamDesc
        this.keepaliveParams       = keepaliveParams
        this.keepalivePolicy       = keepalivePolicy
        this.initialWindowSize     = initialWindowSize
        this.initialConnWindowSize = initialConnWindowSize
        this.writeBufferSize       = writeBufferSize
        this.readBufferSize        = readBufferSize
        this.connectionTimeout     = connectionTimeout
        this.maxHeaderListSize     = maxHeaderListSize
        this.headerTableSize       = headerTableSize
        this.numServerWorkers      = numServerWorkers
    }
}

var defaultServerOptions: ServerOptions = ServerOptions(
    maxReceiveMessageSize: defaultServerMaxReceiveMessageSize,
    maxSendMessageSize:    defaultServerMaxSendMessageSize,
    connectionTimeout:     Duration.second(120),
    writeBufferSize:       defaultWriteBufSize,
    readBufferSize:        defaultReadBufSize
)

//Server options set options such as credentials, codecs, and retention activity parameters.
public interface ServerOption {
    func apply(so: ServerOptions): Unit
}

//Wrap the function of modifying serverOptions into the implementation of the ServerOption interface.
public class FuncServerOption <: ServerOption {
    /* var member f type is (ServerOptions) -> Unit */
    var f: (ServerOptions) -> Unit

    /*
     * The Function is init constructor
     *
     * @param f of (DialOptions)->Unit
     */
    init (f: (ServerOptions) -> Unit) {
        this.f = f
    }

    /**
     * The Function is apply
     *
     * @param dos of DialOptions
     */
    public func apply(sOptions: ServerOptions): Unit {
        f(sOptions)
    }
}

func newFuncServerOption(soFunc: (ServerOptions) -> Unit): FuncServerOption {
    return FuncServerOption(soFunc)
}

/*
 * Returns a ServerOption, which specifies the link interceptor of streaming RPC.
 * The first interceptor will be the outermost,
 * and the last interceptor will be the innermost wrapper that is actually called.
 * All flow interceptors added by this method will be linked.
 */
public func chainStreamInterceptor(interceptors: Array<StreamServerInterceptor>): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.chainStreamInts.appendAll(interceptors)
    })
}

/*
 * Returns a ServerOption, which specifies the link interceptor of a unary RPC.
 * The first interceptor will be the outermost,
 * and the last interceptor will be the innermost wrapper that is actually called.
 * All unary interceptors added by this method will be linked.
 */
public func chainUnaryInterceptor(interceptors: Array<UnaryServerInterceptor>): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.chainUnaryInts.appendAll(interceptors)
    })
}

/*
 * A ServerOption is returned,
 * which sets the connection establishment timeout (including HTTP/2 handshake) for all new connections.
 * If not set, the default value is 120 seconds.
 * A zero or negative value causes an immediate timeout.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 */
public func connectionTimeout(d: Duration): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.connectionTimeout = d
    })
}

//Returns the server option to set server connection credentials.
/*
//TODO: TransportCredentials--tls
public func creds(tc: TransportCredentials): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.creds = tc
    })
}
*/

/*
 * Returns a ServerOption that sets the codec used for message marshaling and unmarshalling.
 * This overrides any content subtype lookups for codecs registered through RegisterCodec.
 */
public func customCodec(codec: BaseCodec): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.codec = codec
    })
}

/*
//TODO: add Codec?
public func forceServerCodec(codec: Codec): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.codec = codec
    })
}
*/

/*
 * Returns a ServerOption used to set the size of the dynamic header table of the stream.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 */
public func headerTableSize(num: UInt32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.headerTableSize = num
    })
}

/*
 * Returns a ServerOption, which sets the click handles of all server transfers to be created.
 * Only one can be installed.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 */
public func inTapHandle(handle: ServerInHandle): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.inTapHandle = handle
    })
}

/*
 * Returns the server option to set the size of the connection window.
 * The minimum window size is 64K. Any value smaller than this value will be ignored.
 */
public func initialConnWindowSize(s: Int32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.initialConnWindowSize = s
    })
}

/*
 * Returns a ServerOption used to set the window size of the stream.
 * The minimum window size is 64K. Any value smaller than this value will be ignored.
 */
public func initialWindowSize(s: Int32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.initialWindowSize = s
    })
}

//Returns the ServerOption that sets the keepalive enforcement policy for the server.
public func keepaliveEnforcementPolicy(ep: EnforcementPolicy): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.keepalivePolicy = ep
    })
}

//Returns a ServerOption, which is used to set the keepalive and max age parameters of the server.
public func keepaliveParams(kp: ServerParameters): ServerOption {
    if (kp.time > EMPTY_TIME && kp.time < Duration.second(1)) {
        kp.time = Duration.second(1)
    }
    return newFuncServerOption({so: ServerOptions =>
        so.keepaliveParams = kp
    })
}

//Returns a ServerOption that limits the number of concurrent streams per ServerTransport.
public func maxConcurrentStreams(mc: UInt32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxConcurrentStreams = mc
    })
}

//Returns a ServerOption that sets the maximum (uncompressed) size of the header list that the server is prepared to accept.
public func maxHeaderListSize(num: UInt32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxHeaderListSize = num
    })
}

/*
 * Returns a ServerOption to set the maximum message size (in bytes) that the server can receive.
 * If not set, gRPC uses the default limit.
 */
public func maxMsgSize(m: Int64): ServerOption {
    return maxRecvMsgSize(m)
}

/*
 * Returns the server option to set the maximum message size (in bytes) that the server can receive.
 * If not set, gRPC uses the default 4MB.
 */
public func maxRecvMsgSize(mr: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxReceiveMessageSize = mr
    })
}

/*
 * Returns the server option to set the maximum message size (in bytes) that the server can send.
 * If not set, gRPC will use the default "math. MaxInt32".
 */
public func MaxSendMsgSize(num: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxSendMessageSize = num
    })
}

/*
 * Returns a ServerOption, which sets the number of goroutines applied to the worker process processing incoming streams.
 * Setting it to zero (the default) disables the worker and generates a new goroutine for each flow.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 */
public func numStreamWorkers(num: UInt32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.numServerWorkers = num
    })
}

/*
 * Returns a ServerOption that sets the compressor for outbound messages.
 * For backward compatibility, all outbound messages will be sent using this compressor,
 * regardless of incoming message compression.
 * By default, server messages are sent using the same compressor as sending request messages.
 * Deprecated: Use coded register compressor instead. Will be in the entire 1. x.
 *  ？ - Use gzip compressor instead
 */
/*
public func rpcCompressor(cp: CompressInputStream): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.cp = cp
    })
}
*/

/*
 * Returns a ServerOption that sets the decompressor for inbound messages.
 * It takes precedence over decompressors registered through encoding. RegisterCompressor.
 * Deprecated: Use coded register compressor instead. Will be in the entire 1. x.
 *  ？- Use gzip decompressor instead
 */
/*
public func rpcDecompressor(dc: Decompressor): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.dc = dc
    })
}
*/

/*
 * Allows you to set the size of the read buffer, which determines how much data can be read at most in a read system call.
 * The default value for this buffer is 32KB.
 * Zero disables the connected read buffer so that the data framer can directly access the underlying conn.
 */
public func readBufferSize(s: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.readBufferSize = s
    })
}

//Returns a ServerOption, which is used to set the statistics handler of the server.
public func statsHandler(h: GrpcHandler): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.statsHandlers.append(h)
    })
}

/*
 * Returns a ServerOption, which sets the StreamServerInterceptor of the server.
 * Only one stream interceptor can be installed.
 */
public func streamInterceptor(si: StreamServerInterceptor): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        match(so.streamInt){
            case Some(v) => throw Exception("The stream server interceptor was already set and may not be reset.")
            case None => so.streamInt = si
        }
    })
}

/*
 * Returns the ServerOption of the UnaryServerInterceptor of the setting server.
 * Only one unary interceptor can be installed.
 * The construction of multiple interceptors (such as links) can be implemented in the caller.
 */
public func unaryInterceptor(usi: UnaryServerInterceptor): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        match(so.unaryInt){
            case Some(v) => throw Exception("The unary server interceptor was already set and may not be reset.")
            case None => so.unaryInt = usi
        }
    })
}

/*
 * Returns the ServerOption that allows adding custom unknown service handlers.
 * The provided method is a bidi streaming RPC service handler.
 * Whenever a request for an unregistered service or method is received,
 * this handler will be called instead of returning an "unimplemented" gRPC error.
 * Processing functions and stream interceptors (if set) can fully access ServerStream, including its context.
 */
public func unknownServiceHandler(streamHandler: StreamHandler): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.unknownStreamDesc = StreamDesc(
            streamName: "unknown_service_handler",
            clientStreams: true,
            serverStreams: true,
            handler: streamHandler
        )
    })
}

/*
 * Determines how much data can be batched before writing lines.
 * The corresponding memory allocation of this buffer will be twice the size of keeping system calls low.
 * The default value for this buffer is 32KB.
 * Zero disables the write buffer so that each write is on the underlying connection.
 * Note: Sending calls may not be directly converted to writing.
 */
public func writeBufferSize(s: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.writeBufferSize = s
    })
}
