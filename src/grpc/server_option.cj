/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the ServerOptions class and ServerOption interface.
 */
package grpc

/**
 * The class is ServerOptions
 * @author lipei
 * @since 0.32.5
 */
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

    /**
     * The Function is init constructor
     *
     * @param codec of BaseCodec, and the Default value is BaseCodec()
     * @param unaryInt of Option<UnaryServerInterceptor>, and the Default value is None
     * @param streamInt of Option<StreamServerInterceptor>, and the Default value is None
     * @param chainUnaryInts of ArrayList<UnaryServerInterceptor>, and the Default value is ArrayList<UnaryServerInterceptor>()
     * @param chainStreamInts of ArrayList<StreamServerInterceptor>, and the Default value is ArrayList<StreamServerInterceptor>()
     * @param inTapHandle of ServerInHandle, and the Default value is ServerInHandle()
     * @param statsHandlers of ArrayList<GrpcHandler>, and the Default value is ArrayList<GrpcHandler>()
     * @param maxConcurrentStreams of UInt32, and the Default value is 0
     * @param maxReceiveMessageSize of Int64, and the Default value is defaultServerMaxReceiveMessageSize
     * @param maxSendMessageSize of Int64, and the Default value is defaultServerMaxSendMessageSize
     * @param unknownStreamDesc of StreamDesc, and the Default value is StreamDesc(isNone
     * @param StreamDesc=StreamDesc(isNone of true)
     * @param keepaliveParams of ServerParameters, and the Default value is ServerParameters()
     * @param keepalivePolicy of EnforcementPolicy, and the Default value is EnforcementPolicy()
     * @param initialWindowSize of Int32, and the Default value is 0
     * @param initialConnWindowSize of Int32, and the Default value is 0
     * @param writeBufferSize of Int64, and the Default value is defaultWriteBufSize
     * @param readBufferSize of Int64, and the Default value is defaultReadBufSize
     * @param connectionTimeout of Duration, and the Default value is Duration.second(120)
     * @param maxHeaderListSize of UInt32, and the Default value is 0
     * @param headerTableSize of UInt32, and the Default value is 0
     * @param numServerWorkers of UInt32, and the Default value is 0
     * @since 0.32.5
     */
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

/**
 * Server options set options such as credentials, codecs, and retention activity parameters.
 * @author lipei
 * @since 0.32.5
 */
public interface ServerOption {

    /*
     * The Function is apply
     *
     * @param so of ServerOptions
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    func apply(so: ServerOptions): Unit
}

/**
 * Wrap the function of modifying serverOptions into the implementation of the ServerOption interface.
 * @author lipei
 * @since 0.32.5
 */
public class FuncServerOption <: ServerOption {
    /* var member f type is (ServerOptions) -> Unit */
    var f: (ServerOptions) -> Unit

    /*
     * The Function is init constructor
     *
     * @param f of (DialOptions)->Unit
     */
    public init (f: (ServerOptions) -> Unit) {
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

/**
 * Returns a ServerOption, which specifies the link interceptor of streaming RPC.
 * The first interceptor will be the outermost,
 * and the last interceptor will be the innermost wrapper that is actually called.
 * All flow interceptors added by this method will be linked.
 *
 * @param interceptors of Array<StreamServerInterceptor>
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func chainStreamInterceptor(interceptors: Array<StreamServerInterceptor>): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.chainStreamInts.appendAll(interceptors)
    })
}

/**
 * Returns a ServerOption, which specifies the link interceptor of a unary RPC.
 * The first interceptor will be the outermost,
 * and the last interceptor will be the innermost wrapper that is actually called.
 * All unary interceptors added by this method will be linked.
 *
 * @param interceptors of Array<UnaryServerInterceptor>
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func chainUnaryInterceptor(interceptors: Array<UnaryServerInterceptor>): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.chainUnaryInts.appendAll(interceptors)
    })
}

/**
 * A ServerOption is returned,
 * which sets the connection establishment timeout (including HTTP/2 handshake) for all new connections.
 * If not set, the default value is 120 seconds.
 * A zero or negative value causes an immediate timeout.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 *
 * @param d of Duration
 *
 * @return Type of ServerOption
 * @since 0.32.5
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

/**
 * Returns a ServerOption that sets the codec used for message marshaling and unmarshalling.
 * This overrides any content subtype lookups for codecs registered through RegisterCodec.
 *
 * @param codec of BaseCodec
 *
 * @return Type of ServerOption
 * @since 0.32.5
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

/**
 * Returns a ServerOption used to set the size of the dynamic header table of the stream.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 *
 * @param num of UInt32
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func headerTableSize(num: UInt32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.headerTableSize = num
    })
}

/**
 * Returns a ServerOption, which sets the click handles of all server transfers to be created.
 * Only one can be installed.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 *
 * @param handle of ServerInHandle
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func inTapHandle(handle: ServerInHandle): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.inTapHandle = handle
    })
}

/**
 * Returns the server option to set the size of the connection window.
 * The minimum window size is 64K. Any value smaller than this value will be ignored.
 *
 * @param s of Int32
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func initialConnWindowSize(s: Int32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.initialConnWindowSize = s
    })
}

/**
 * Returns a ServerOption used to set the window size of the stream.
 * The minimum window size is 64K. Any value smaller than this value will be ignored.
 *
 * @param num of Int32
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func setInitialWindowSize(num: Int32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.initialWindowSize = num
    })
}

/**
 * Returns the ServerOption that sets the keepalive enforcement policy for the server.
 *
 * @param ep of EnforcementPolicy
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func keepaliveEnforcementPolicy(ep: EnforcementPolicy): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.keepalivePolicy = ep
    })
}

/**
 * Returns a ServerOption, which is used to set the keepalive and max age parameters of the server.
 *
 * @param kp of ServerParameters
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func keepaliveParams(kp: ServerParameters): ServerOption {
    if (kp.time > EMPTY_TIME && kp.time < Duration.second(1)) {
        kp.time = Duration.second(1)
    }
    return newFuncServerOption({so: ServerOptions =>
        so.keepaliveParams = kp
    })
}

/**
 * Returns a ServerOption that limits the number of concurrent streams per ServerTransport.
 *
 * @param mc of UInt32
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func maxConcurrentStreams(mc: UInt32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxConcurrentStreams = mc
    })
}

/**
 * Returns a ServerOption that sets the maximum (uncompressed) size of the header list that the server is prepared to accept.
 *
 * @param num of UInt32
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func maxHeaderListSize(num: UInt32): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxHeaderListSize = num
    })
}

/**
 * Returns a ServerOption to set the maximum message size (in bytes) that the server can receive.
 * If not set, gRPC uses the default limit.
 *
 * @param m of Int64
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func maxMsgSize(m: Int64): ServerOption {
    return maxRecvMsgSize(m)
}

/**
 * Returns the server option to set the maximum message size (in bytes) that the server can receive.
 * If not set, gRPC uses the default 4MB.
 *
 * @param mr of Int64
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func maxRecvMsgSize(mr: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxReceiveMessageSize = mr
    })
}

/**
 * Returns the server option to set the maximum message size (in bytes) that the server can send.
 * If not set, gRPC will use the default "math. MaxInt32".
 *
 * @param num of Int64
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func maxSendMsgSize(num: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.maxSendMessageSize = num
    })
}

/**
 * Returns a ServerOption, which sets the number of goroutines applied to the worker process processing incoming streams.
 * Setting it to zero (the default) disables the worker and generates a new goroutine for each flow.
 * Experimental. Note: This API is experimental and may be changed or deleted in future versions.
 *
 * @param num of UInt32
 *
 * @return Type of ServerOption
 * @since 0.32.5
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

/**
 * Allows you to set the size of the read buffer, which determines how much data can be read at most in a read system call.
 * The default value for this buffer is 32KB.
 * Zero disables the connected read buffer so that the data framer can directly access the underlying conn.
 *
 * @param s of Int64
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func readBufferSize(s: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.readBufferSize = s
    })
}

/**
 * Returns a ServerOption, which is used to set the statistics handler of the server.
 *
 * @param h of GrpcHandler
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func statsHandler(h: GrpcHandler): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.statsHandlers.append(h)
    })
}

/**
 * Returns a ServerOption, which sets the StreamServerInterceptor of the server.
 * Only one stream interceptor can be installed.
 *
 * @param si of StreamServerInterceptor
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func streamInterceptor(si: StreamServerInterceptor): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        match(so.streamInt){
            case Some(v) => throw Exception("The stream server interceptor was already set and may not be reset.")
            case None => so.streamInt = si
        }
    })
}

/**
 * Returns the ServerOption of the UnaryServerInterceptor of the setting server.
 * Only one unary interceptor can be installed.
 * The construction of multiple interceptors (such as links) can be implemented in the caller.
 *
 * @param usi of UnaryServerInterceptor
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func unaryInterceptor(usi: UnaryServerInterceptor): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        match(so.unaryInt){
            case Some(v) => throw Exception("The unary server interceptor was already set and may not be reset.")
            case None => so.unaryInt = usi
        }
    })
}

/**
 * Returns the ServerOption that allows adding custom unknown service handlers.
 * The provided method is a bidi streaming RPC service handler.
 * Whenever a request for an unregistered service or method is received,
 * this handler will be called instead of returning an "unimplemented" gRPC error.
 * Processing functions and stream interceptors (if set) can fully access ServerStream, including its context.
 *
 * @param streamHandler of StreamHandler
 *
 * @return Type of ServerOption
 * @since 0.32.5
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

/**
 * Determines how much data can be batched before writing lines.
 * The corresponding memory allocation of this buffer will be twice the size of keeping system calls low.
 * The default value for this buffer is 32KB.
 * Zero disables the write buffer so that each write is on the underlying connection.
 * Note: Sending calls may not be directly converted to writing.
 *
 * @param s of Int64
 *
 * @return Type of ServerOption
 * @since 0.32.5
 */
public func writeBufferSize(s: Int64): ServerOption {
    return newFuncServerOption({so: ServerOptions =>
        so.writeBufferSize = s
    })
}
