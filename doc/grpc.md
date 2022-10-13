# grpc 三方库server端使用说明文档
## 模块 grpc
一个高性能、开源和通用的 RPC 框架，基于ProtoBuf(Protocol Buffers) 序列化协议开发，且支持众多开发语言。  
面向服务端和移动端，基于 HTTP/2 设计，带来诸如双向流、流控、头部压缩、单 TCP 连接上的多复用请求等特。  
这些特性使得其在移动设备上表现更好，更省电和节省空间占用。

## 1. grpc 包
此包主要用于 提供grpc的server端和client端的主要功能接口。 

### 1.01 class Server
服务器是用于服务RPC请求的gRPC服务器。

```cangjie
public class Server {
    
    /**
     * 根据可选择参数，创建 Server 实例。
     * 参数 opts - Server的服务器选项设置类
     * 参数 lis - HashMap 数据结构， key 为 GRPCServerSocket, value 为 Bool 类型
     * 参数 conns - 包含所有活动服务器传输。它是一个映射，key 为监听地址，值是属于该侦听器的活动传输集。
     * 参数 server - Bool 数据类型，是否已经启动服务
     * 参数 drain - Bool 数据类型，是否已经排空
     * 参数 services - HashMap 数据结构， key 为 service 名称, value 为有关服务的信息类 ServiceInfoInside 数据类型
     * 参数 czData - 用于存储ClientConn、addrConn和Server的channelz相关数据
     */
    public init(opts!: ServerOptions = ServerOptions(),
            lis!: HashMap<GRPCServerSocket, Bool> = HashMap<GRPCServerSocket, Bool>(),
            conns!: HashMap<String, HashMap<ServerTransport, Bool>> = HashMap<String, HashMap<ServerTransport, Bool>>(),
            server!: Bool = false,
            drain!: Bool = false,
            services!: HashMap<String, ServiceInfoInside> = HashMap<String, ServiceInfoInside>(),
            czData!: ChannelzDataInside = ChannelzDataInside())

    /**
     * 创建了一个 gRPC 服务器，该服务器没有注册服务，也没有开始接受请求。
     * 参数 opts - Array 数据结构， 服务器选项设置诸如凭据、编解码器和保留活动参数等选项
     * 返回值 Server - Server 实例
     */
    public static func newServer(opt: Array<ServerOption>): Server
    
    /**
     * 向gRPC服务器注册服务及其实现。这必须在调用服务之前调用。
     * 参数 desc - RPC 服务的规范
     * 参数 ss - MessageLite 数据结构，可以是实际应用中自行实现的protobuf实现类
     * 注意：参数 ss 在当前版本支持的参数类型为MessageLite，后续版本更迭会修改参数类型为Any
     */
    public func registerService(desc: ServiceDesc, ss: MessageLite): Unit
    
    /**
     * 返回从服务名称到服务信息的映射。服务名称包括包名称，形式为<package>、<Service>。
     * 返回值 HashMap<String, ServiceInfo> - HashMap 数据结构， key 为 service 名称, value 为 ServiceInfo 数据类型
     */
    public func getServiceInfo(): HashMap<String, ServiceInfo>
    
    /**
     * 接受监听器lis上的传入连接，为每个连接创建一个新的ServerTransport和service 数据处理线程。
     * 在数据处理线程中，读取gRPC请求，然后调用注册的处理程序来回复它们。
     * 当lis接受失败并出现致命错误时，Serve返回。此方法返回时，lis将关闭。
     * 除非调用Stop或GracefulStop，否则Serve将返回非零错误。
     * 参数 ss - GRPCServerSocket 数据结构， 成员变量 ss 中封装 SocketServer/TlsSocketServer
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public func serve(ss: GRPCServerSocket): GrpcError
    
    /**
     * ServeHTTP通过响应gRPC请求r，通过在gRPC服务器s中查找请求的gRPC方法，实现了Go标准库的http处理程序接口。
     * 提供的HTTP请求必须通过HTTP/2连接到达。当使用Go标准库的服务器时，实际上这意味着请求也必须通过TLS到达。
     * 要在gRPC和现有http处理程序之间共享一个端口（如https的443），请使用根http处理程序，如：
     *    if r.ProtoMajor == 2 && strings.HasPrefix(
     *        r.Header.Get("Content-Type"), "application/grpc") {
     *        grpcServer.ServeHTTP(w, r)
     *    } else {
     *        yourMux.ServeHTTP(w, r)
     *    }
     * 请注意，ServeHTTP使用Go的HTTP/2服务器实现，它与grpc Go的HTTP/2服务器完全分离。
     * 两条路径之间的性能和特性可能有所不同。ServeHTTP不支持通过GRPCGo的HTTP/2服务器提供的一些gRPC功能。
     *
     * 参数 w - ResponseWriteStream 接口，用于处理响应信息。
     * 参数 r - Request 数据结构，暂未实现
     */
    public func serveHTTP(w: ResponseWriteStream, r: Request): Unit
   
    /**
     * 停止停止gRPC服务器。它会立即关闭所有打开的连接和侦听器。
     * 它将取消服务器端的所有活动RPC，客户端上相应的挂起RPC将收到连接错误通知。
     */
    public func stop(): Unit

    /**
     * 优雅地停止gRPC服务器。它将停止服务器接受新的连接、RPC和块，直到所有挂起的RPC完成。
     */
    public func gracefulStop(): Unit

}
```

### 1.02 interface ServerOption
服务器选项设置诸如凭据、编解码器和保留活动参数等选项。

```cangjie
public interface ServerOption {
    /**
     * 传入参数so，执行apply函数。
     * 参数 so - Server的服务器选项设置类
     */
    func apply(so: ServerOptions): Unit
}
```

### 1.03 ServerOption
调用对应函数，对服务器选项设置诸如凭据、编解码器和保留活动参数等选项进行赋值。

```cangjie
/**
 * 返回一个 ServerOption，该选项指定流式RPC的链接拦截器。
 * 第一个拦截器将是最外层的，而最后一个拦截程序将是真正调用的最内层包装器。
 * 通过此方法添加的所有流拦截器将被链接。
 * 参数 interceptors - Array<StreamServerInterceptor> 数据类型
 * 返回值 ServerOption - 接口类型
 */
public func chainStreamInterceptor(interceptors: Array<StreamServerInterceptor>): ServerOption

/**
 * 返回一个 ServerOption，该选项指定一元RPC的链接拦截器。
 * 第一个拦截器将是最外层的，而最后一个拦截程序将是真正调用的最内层包装器。
 * 通过此方法添加的所有一元拦截器都将被链接。
 * 参数 interceptors - Array<UnaryServerInterceptor> 数据类型
 * 返回值 ServerOption - 接口类型
 */
public func chainUnaryInterceptor(interceptors: Array<UnaryServerInterceptor>): ServerOption

/**
 * 返回一个 ServerOption，该选项设置所有新连接的连接建立超时（包括HTTP/2握手）。
 * 如果未设置，默认值为120秒。
 * 零值或负值将导致立即超时。
 * 实验的
 * 注意：此API是实验性的，可能会在以后的版本中更改或删除。
 * 参数 d - Duration 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func connectionTimeout(d: Duration): ServerOption

/**
 * 返回为服务器连接设置凭据的ServerOption。
 * 参数 tc - Duration 数据类型
 * 返回值 ServerOption - 接口类型， 暂未实现
 */
//public func creds(tc: TransportCredentials): ServerOption

/**
 * 返回一个 ServerOption，该选项设置用于消息封送和解封送的编解码器。
 * 这将覆盖通过RegisterCodec注册的编解码器的任何内容子类型查找。
 * 不推荐使用：使用encoding.RegisterCodec注册编解码器。服务器将根据传入请求的头自动使用注册的编解码器。
 * 参数 codec - BaseCodec 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func customCodec(codec: BaseCodec): ServerOption

/**
 * 返回一个 ServerOption，该选项设置用于消息封送和解封送的编解码器。
 * 这将覆盖通过RegisterCodec注册的编解码器的任何内容子类型查找。
 * 参数 codec - Codec 数据类型
 * 返回值 ServerOption - 接口类型， 暂未实现
 */
//public func forceServerCodec(codec: Codec): ServerOption

/**
 * 返回一个 ServerOption，用于设置流的动态头表的大小。
 * 参数 num - UInt32 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func headerTableSize(num: UInt32): ServerOption

/**
 * 返回一个 ServerOption，该选项设置要创建的所有服务器传输的点击句柄。只能安装一个。
 * 参数 handle - ServerInHandle 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func inTapHandle(handle: ServerInHandle): ServerOption

/**
 * 返回设置连接窗口大小的服务器选项。
 * 窗口大小的下限为64K，任何小于该值的值都将被忽略。
 * 参数 s - Int32 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func initialConnWindowSize(s: Int32): ServerOption

/**
 * 返回一个 ServerOption，用于设置流的窗口大小。
 * 窗口大小的下限为64K，任何小于该值的值都将被忽略。
 * 参数 s - Int32 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func initialWindowSize(s: Int32): ServerOption

/**
 * 返回为服务器设置keepalive强制策略的ServerOption。
 * 参数 ep - EnforcementPolicy 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func keepaliveEnforcementPolicy(ep: EnforcementPolicy): ServerOption

/**
 * 返回一个 ServerOption，用于设置服务器的keepalive和max age参数。
 * 参数 kp - ServerParameters 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func keepaliveParams(kp: ServerParameters): ServerOption

/**
 * 返回一个 ServerOption，该选项将对每个ServerTransport的并发流数量施加限制。
 * 参数 mc - UInt32 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func maxConcurrentStreams(mc: UInt32): ServerOption

/**
 * 返回一个 ServerOption，该选项设置服务器准备接受的头列表的最大（未压缩）大小。
 * 参数 num - UInt32 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func maxHeaderListSize(num: UInt32): ServerOption

/**
 * MaxMsgSize返回一个 ServerOption，以设置服务器可以接收的最大消息大小（以字节为单位）。
 * 如果未设置，gRPC将使用默认限制。
 * 不推荐使用：改用MaxRecvMsgSize。
 * 参数 m - Int64 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func maxMsgSize(m: Int64): ServerOption

/**
 * 返回服务器选项，以设置服务器可以接收的最大消息大小（以字节为单位）。
 * 如果未设置，gRPC将使用默认的4MB。
 * 参数 mr - Int64 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func maxRecvMsgSize(mr: Int64): ServerOption

/**
 * 返回服务器选项，以设置服务器可以发送的最大消息大小（以字节为单位）。
 * 如果未设置，gRPC将使用默认的“math.MaxInt32”。
 * 参数 num - Int64 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func maxSendMsgSize(num: Int64): ServerOption

/**
 * 返回一个 ServerOption，该选项设置应用于处理传入流的工作进程的数量。
 * 将其设置为零（默认值）将禁用worker并为每个流生成一个新的线程。
 * 注意：此API是实验性的，可能会在以后的版本中更改或删除。
 * 参数 num - UInt32 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func numStreamWorkers(num: UInt32): ServerOption

/**
 * 返回一个 ServerOption，该选项设置出站消息的压缩器。
 * 为了向后兼容，所有出站消息都将使用此压缩器发送，而不考虑传入消息压缩。
 * 默认情况下，服务器消息将使用与发送请求消息相同的压缩器发送。
 * 不推荐使用：改用编码寄存器压缩程序。将在整个1.x。
 * ？ - 改用gzip的压缩器
 * 参数 cp -CompressInputStream 数据类型
 * 返回值 ServerOption - 接口类型，暂未实现。
 */
//public func rPCCompressor(cp: CompressInputStream): ServerOption

/**
 * 返回一个 ServerOption，该选项设置入站消息的解压缩器。
 * 它的优先级高于通过encoding.RegisterCompressor注册的解压缩程序。
 * 不推荐使用：改用编码寄存器压缩程序。将在整个1.x。
 * ？- 改用gzip的解压缩器
 * 参数 num - Int64 数据类型
 * 返回值 ServerOption - 接口类型，暂未实现。
 */
//public func rPCDecompressor(dc: Decompressor): ServerOption

/**
 * 允许您设置读取缓冲区的大小，这决定了一次读取系统调用最多可以读取多少数据。
 * 此缓冲区的默认值为32KB。
 * Zero将禁用连接的读取缓冲区，以便数据成帧器可以直接访问底层conn。
 * 参数 s - Int64 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func readBufferSize(s: Int64): ServerOption

/**
 * 返回一个 ServerOption，用于设置服务器的统计处理程序。
 * 参数 h - GrpcHandler 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func statsHandler(h: GrpcHandler): ServerOption

/**
 * 返回一个 ServerOption，该选项设置服务器的StreamServerInterceptor。
 * 只能安装一个流拦截器。
 * 参数 si - StreamServerInterceptor 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func streamInterceptor(si: StreamServerInterceptor): ServerOption

/**
 * 返回设置服务器的UnaryServerInterceptor的ServerOption。
 * 只能安装一个一元拦截器。
 * 多个拦截器的构造（例如链接）可以在调用方实现。
 * 参数 usi - UnaryServerInterceptor 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func unaryInterceptor(usi: UnaryServerInterceptor): ServerOption

/**
 * 返回允许添加自定义未知服务处理程序的ServerOption。
 * 提供的方法是一个bidi-streaming RPC服务处理程序，每当收到未注册服务或方法的请求时，将调用该处理程序，而不是返回“未实现”的gRPC错误。
 * 处理函数和流拦截器（如果设置）可以完全访问ServerStream，包括其上下文。
 * 参数 streamHandler - StreamHandler 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func unknownServiceHandler(streamHandler: StreamHandler): ServerOption

/**
 * 确定在对线路进行写入之前可以批处理多少数据。
 * 该缓冲区的相应内存分配将是保持系统调用低的大小的两倍。
 * 此缓冲区的默认值为32KB。
 * 零将禁用写入缓冲区，以便每次写入都在基础连接上。
 * 注意：发送呼叫可能不会直接转换为写入。
 * 参数 s - Int64 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func writeBufferSize(s: Int64): ServerOption
```

### 1.04 class ServerStream
实现服务器端流。

```cangjie
public class ServerStream <: Stream {
    
    /**
     * 根据可选择参数，创建 ServerStream 实例。
     * 参数 stss - ServerTransport 数据结构，是所有gRPC服务器端传输实现的通用父类
     * 参数 stream - Stream 数据结构，表示传输层中的RPC
     * 参数 parser - Parser 数据结构，解析器从底层读取器读取完整的gRPC消息
     * 参数 codec - BaseCodec 数据类型，包含编解码器和编码的功能
     * 参数 maxReceiveMessageSize - Int64 数据类型
     * 参数 maxSendMessageSize - Int64 数据结构
     * 参数 statsHandler - Array<GrpcHandler> 数据类型，GrpcHandler 定义相关统计处理的接口
     */
    public init(stss!: ServerTransport,
            stream!: Stream = Stream(isNone: true),
            parser!: Parser = Parser(),
            codec!: BaseCodec = BaseCodec(),
            maxReceiveMessageSize!: Int64 = 0,
            maxSendMessageSize!: Int64 = 0,
            statsHandler!: Array<GrpcHandler> = Array<GrpcHandler>()
            )
    
    /**
     * 设置头元数据。它可以被多次调用。
     * 多次调用时，将合并所有提供的元数据。
     * 发生以下情况之一时，将发送所有元数据：
     *  -调用 sendHeader()；
     *  -发出第一个响应；
     *  -发送RPC状态（错误或成功）。
     * 参数 md - HashMap 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public override func setHeader(md: HashMap<String, Array<String>>): GrpcError
    
    /**
     * 发送标头元数据。将发送由 setHeader() 设置的提供的md和标头。
     * 如果多次调用，则会失败。
     * 参数 md - HashMap 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public override func sendHeader(md: HashMap<String, Array<String>>): GrpcError
    
    /**
     * 设置将随RPC状态一起发送的尾部元数据。多次调用时，将合并所有提供的元数据。
     * 参数 md - HashMap 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public override func setTrailer(md: HashMap<String, Array<String>>): GrpcError
    
    /**
     * 发送消息。出现错误时，sendMsg中止流，并直接返回错误。
     *  sendMsg阻止，直到：
     *    -有足够的流量控制来安排m的运输，或
     *    -流完成，或
     *    -溪流中断。
     * 不会等到客户端收到消息。过早关闭流可能会导致消息丢失。
     * 让一个goroutine同时调用SendMsg和另一个goroutine同时在同一个流上调用RecVMS是安全的，
     * 但在不同的goroutines中在同一流上调用SendMsg是不安全的。
     * 参数 m - MessageLite 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     * 注意：参数 m 在当前版本支持的参数类型为MessageLite，后续版本更迭会修改参数类型为Any
     */
    public func sendMsg(m: MessageLite): GrpcError
    
    /**
     * 阻塞，直到它接收到m中的消息或流完成。
     * 当客户端执行CloseSend时，它返回io EOF。对于任何非EOF错误，流将被中止，错误包含RPC状态。
     * 让一个goroutine同时调用SendMsg和另一个goroutine同时在同一个流上调用RecVMs是安全的，
     * 但在不同的goroutines中在同一流上调用RECVMs是不安全的。
     * 参数 m - MessageLite 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     * 注意：参数 m 在当前版本支持的参数类型为MessageLite，后续版本更迭会修改参数类型为Any
     */
    public func recvMsg(m: MessageLite): GrpcError
}
```

### 1.05 class MethodDesc
表示RPC服务的方法规范。

```cangjie
public class MethodDesc {
    public var methodName: String

	public var handler: (MessageLite, (MessageLite) -> GrpcError, ?UnaryServerInterceptor) -> (MessageLite, GrpcError)

	/**
     * 根据可选择参数，创建 MethodDesc 实例。
     * 参数 methodName - String 数据结构
     * 参数 handler - 函数 数据结构
     */
	public init(methodName!: String = "",
                handler!: (MessageLite, (MessageLite) -> GrpcError, ?UnaryServerInterceptor) -> (MessageLite, GrpcError))
}
```

### 1.06 class ServiceDesc
表示RPC服务的规范.

```cangjie
public class ServiceDesc {
    public var serviceName: String = ""

	/*
	 * 指向服务接口的指针。
	 * 用于检查用户提供的实现是否满足接口要求。
	 */
	public var handlerType: Any
	public var methods: Array<MethodDesc> = Array<MethodDesc>()
	public var streams: Array<StreamDesc> = Array<StreamDesc>()
	public var metadata: Any

	/**
     * 根据可选择参数，创建 ServiceDesc 实例。
     * 参数 serviceName - String 数据结构
     * 参数 handlerType - Any 数据结构
     * 参数 methods - Array<MethodDesc> 数据结构
     * 参数 streams - Array<StreamDesc> 数据结构
     * 参数 metadata - Any 数据结构
     */
	public init(serviceName!: String = "",
	            handlerType!: Any,
	            methods!: Array<MethodDesc> = Array<MethodDesc>(),
	            streams!: Array<StreamDesc> = Array<StreamDesc>(),
	            metadata!: Any)
}
```

### 1.07 class MethodInfo
包含有关RPC的信息，包括其方法名称和类型。

```cangjie
public class MethodInfo {
    //该名称只是方法名，不包含服务名或包名。
    public var name: String

    //指示RPC是否是客户端流式RPC。
    public var isClientStream: Bool

    //指示RPC是否是服务器流式RPC。
    public var isServerStream: Bool
	
	/**
     * 根据可选择参数，创建 MethodInfo 实例。
     * 参数 name - String 数据结构
     * 参数 isClientStream - Bool 数据结构
     * 参数 isServerStream - Bool 数据结构
     */
	public init(name!: String = "", isClientStream!: Bool = false, isServerStream!: Bool = false)
}
```

### 1.08 class ServiceInfo
包含服务的一元RPC方法信息、流式RPC方法信息和元数据。

```cangjie
public class ServiceInfo {
    public var methods: Array<MethodInfo> = Array<MethodInfo>()

	//元数据是注册服务时在ServiceDesc中指定的元数据。
	public var metadata: Any
	
	/**
     * 根据可选择参数，创建 ServiceInfo 实例。
     * 参数 methods - Array<MethodInfo> 数据结构
     * 参数 metadata - Any 数据结构
     */
	public init(methods!: Array<MethodInfo> = Array<MethodInfo>(), metadata!: Any)
}
```

### 1.09 class StreamHandler
定义gRPC服务器调用的处理程序，以完成流式RPC的执行。

```cangjie
public class StreamHandler {
    
    //函数类型
    public var f: (Any, ServerStream) -> GrpcError
    
    /**
     * 根据参数函数f，创建 StreamHandler 实例。
     * 参数 f - 函数类型
     */
    public init(f: (Any, ServerStream) -> GrpcError)
}
```

### 1.10 class UnaryHandler
定义由UnaryServerInterceptor调用的处理程序，以完成一元RPC的正常执行。  
如果一个UnaryHandler返回一个错误，它应该由状态包生成，或者是上下文错误之一。  
否则，gRPC将使用Unknown作为状态代码，使用Error()作为RPC的状态消息。

```cangjie
public class UnaryHandler {
    
    //函数类型
    public var f: (Any) -> (Any, GrpcError)
    
    /**
     * 根据参数函数f，创建 StreamServerInterceptor 实例。
     * 参数 f - 函数类型
     */
    public init(f: (Any) -> (Any, GrpcError))
}
```

### 1.11 class StreamServerInterceptor
提供了一个钩子来拦截服务器上流式RPC的执行。
info包含拦截器可以操作的RPC的所有信息。处理程序是服务方法实现。拦截器负责调用处理程序来完成RPC。

```cangjie
public class StreamServerInterceptor {
    
    //函数类型
    public var f: (Any, ServerStream, StreamServerInfo, StreamHandler) -> GrpcError
    
    /**
     * 根据参数函数f，创建 StreamServerInterceptor 实例。
     * 参数 f - 函数类型
     */
    public init(f: (Any, ServerStream, StreamServerInfo, StreamHandler) -> GrpcError)
}
```

### 1.12 class UnaryServerInterceptor
提供了一个钩子来拦截服务器上一元RPC的执行。info包含拦截器可以操作的这个RPC的所有信息。  
handler是服务方法实现的包装器。拦截器负责调用处理程序来完成RPC。

```cangjie
public class UnaryServerInterceptor {
    
    //函数类型
    public var f: (Any, UnaryServerInfo, UnaryHandler) -> (MessageLite, GrpcError)
    
    /**
     * 根据参数函数f，创建 StreamServerInterceptor 实例。
     * 参数 f - 函数类型
     */
    public init(f: (Any, UnaryServerInfo, UnaryHandler) -> (MessageLite, GrpcError))
}
```

### 1.13 class StreamServerInfo
包含关于服务器端流式RPC的各种信息。拦截器可以改变所有每rpc信息。

```cangjie
public class StreamServerInfo {
    //完整的RPC方法字符串，即/package.service/method。
    public var fullMethod: String = ""

	//指示RPC是否是客户端流RPC。
	public var isClientStream: Bool = false

	//指示RPC是否是服务器流RPC。
	public var isServerStream: Bool = false

	/**
     * 根据可选择参数，创建 StreamServerInfo 实例。
     * 参数 fullMethod - String 数据结构
     * 参数 isClientStream - Bool 数据结构
     * 参数 isServerStream - Bool 数据结构
     */
	public init(fullMethod!: String = "",
         isClientStream!: Bool = false,
         isServerStream!: Bool = false)
}
```

### 1.14 class UnaryServerInfo
包含关于服务器端一元RPC的各种信息。拦截器可以改变所有每rpc信息。

```cangjie
public class UnaryServerInfo {
    
    //服务器是用户提供的服务实现。这是只读的。
	public var server: Any

	//是完整的RPC方法字符串，即/package.service/method。
	public var fullMethod: String = ""

	/**
     * 根据可选择参数，创建 UnaryServerInfo 实例。
     * 参数 server - Any 数据结构
     * 参数 fullMethod - String 数据结构
     */
	public init(server!: Any, fullMethod!: String = "")
}
```


## 2. transport 包
此包主要用于提供grpc的应用中的类和接口.

### 2.01 class ServerConfig
包含建立服务器传输的所有配置。

```cangjie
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
     * 根据可选择参数，创建 ServerConfig 实例。
     * 参数 maxStreams - UInt32 数据结构
     * 参数 connectionTimeout - Duration 数据结构
     * 参数 inTapHandle - ServerInHandle 数据结构
     * 参数 statsHandlers - ArrayList<GrpcHandler> 数据结构
     * 参数 keepaliveParams - ServerParameters 数据结构
     * 参数 keepalivePolicy - EnforcementPolicy 数据结构
     * 参数 initialWindowSize - Int32 数据结构
     * 参数 initialConnWindowSize - Int32 数据结构
     * 参数 writeBufferSize - Int64 数据结构
     * 参数 readBufferSize - Int64 数据结构
     * 参数 maxHeaderListSize - UInt32 数据结构
     * 参数 headerTableSize - UInt32 数据结构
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
                headerTableSize       !: UInt32 = 0)
}
```

### 2.02 class Stream
表示传输层中的RPC。

```cangjie
public open class Stream <: InputStream {
    
    /**
     * 根据可选择参数，创建 Stream 实例。
     * 参数 id - UInt32 数据结构，流 id
     * 参数 method - String 数据结构，mothod 名称
     * 参数 recvCompress - String 数据结构，接收压缩名称
     * 参数 st - Option<ServerTransport> 数据结构，ServerTransport 是所有 gRPC 服务器端传输实现的通用父类
     * 参数 fc - InFlow 数据结构，流入处理入站流量控制
     * 参数 contentSubtype - String 数据结构，是请求的内容子类型
     * 参数 isNone - Bool 数据结构，创建的实例是否是空结构
     */
    public init(id!: UInt32 = 0,
                method! : String = "",
                recvCompress! : String = "",
                st!: ?ServerTransport = None,
                fc!: InFlow = NULL_INFLOW,
                contentSubtype!: String = "",
                isNone!: Bool = false)

    /**
     * 从输入流中读取数据放到 data 中
     * 参数 data - 读取数据存放的缓冲区，若 buffer 为空则抛出异常
     * 返回值 Int64 - 读取成功，返回读取字节数
     * 若流被关闭或者没有数据可读，则返回 0
     * 读取失败，则抛出异常
     */
    public func read(data: Array<Byte>): Int64
    
    /**
     * 返回应用于入站消息的压缩算法。如果未应用压缩，则为空字符串。
     * 返回值 String - 返回应用于入站消息的压缩算法名称
     */
    public func getRecvCompress(): String
    
    /**
     * 拖车返回缓存的拖车metedata。请注意，如果在完成整个流之后不调用它，它可能只返回空的MD.客户端。
     * 只有在流结束后，即读或写返回io.EOF，它才能安全地读取。
     * 返回值 HashMap<String, Array<String>> - 返回拖车返回缓存的拖车metedata
     */
    public func getTrailer(): HashMap<String, Array<String>>
    
    /**
     * 返回请求的内容子类型。
     * 返回值 String - 返回请求的内容子类型名称
     */
    public func getContentSubtype(): String
    
    /**
     * 返回流的方法。
     * 返回值 String - 返回流的方法名称
     */
    public func getMethod(): String
    
    /**
     * 状态返回从服务器接收的状态。只有在流结束后，也就是在完成关闭后，才能安全读取状态。
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public func getStatus(): GrpcError
    
    /**
     * 设置头元数据。这可以被称为多次。仅限服务器端。这不应与其他数据写入并行调用。
     * 参数 md - HashMap<String, Array<String>>，头部的键值对数据
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public open func setHeader(md: HashMap<String, Array<String>>): GrpcError
    
    /**
     * 发送给定的头元数据。给定元数据与之前调用SetHeader设置的任何元数据组合，然后写入传输流。
     * 参数 md - HashMap<String, Array<String>>，头部的键值对数据
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public open func sendHeader(md: HashMap<String, Array<String>>): GrpcError
    
    /**
     * 设置服务器将随RPC状态一起发送的尾部元数据。这可以调用多次。仅服务器端。
     * 这不应与其他数据写入并行调用。
     * 参数 md - HashMap<String, Array<String>>，头部的键值对数据
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public open func setTrailer(md: HashMap<String, Array<String>>): GrpcError
}
```

### 2.03 class ServerTransport
提供了一个钩子来拦截服务器上一元RPC的执行。info包含拦截器可以操作的这个RPC的所有信息。  
handler是服务方法实现的包装器。拦截器负责调用处理程序来完成RPC。

```cangjie
public abstract class ServerTransport <: Hashable & Equatable<ServerTransport> {
    
    /**
     * 使用给定的处理程序接收传入流。
     * 参数 handle - 函数类型
     * 参数 traceCtx - 函数类型
     */
    public func handleStreams(handle: (Stream) -> Unit, traceCtx: (String) -> Unit): Unit

	/**
     * 发送给定流的头元数据。不能对所有流调用WriteHeader。
     * 参数 s - Stream 数据结构
     * 参数 md - HashMap 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
	public func writeHeader(s: Stream, md: HashMap<String, Array<String>>): GrpcError

	/**
     * 发送给定流的数据。不能对所有流调用Write。
     * 参数 s - Stream 数据结构
     * 参数 hdr - Array<UInt8> 数据结构
     * 参数 data - Array<UInt8> 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
	public func write(s: Stream, hdr: Array<UInt8>, data: Array<UInt8>, opts: Bool): GrpcError

	/**
     * 将流的状态发送给客户端。WriteStatus是对流进行的最后一个调用，并且总是发生。
     * 参数 s - Stream 数据结构
     * 参数 st - GrpcError 数据结构
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
	public func writeStatus(s: Stream, st: GrpcError): GrpcError

	/**
     * 关闭会撕裂传输线。一旦调用，就不应再访问传输。所有挂起的流及其处理程序将异步终止。
     */
	public func close(): Unit

	/**
     * 返回远程网络地址。
     * 返回值 SocketAddress - SocketAddress 数据结构，返回远程网络地址。
     */
	public func getRemoteAddr(): SocketAddress

	/**
     * 通知客户端此ServerTransport停止接受新的RPC。
     */
	public func drain(): Unit

	/**
     * 增加通过此传输发送的消息数。
     */
	public func incrMsgSent(): Unit

	/**
     * 增加通过此传输接收的消息数。
     */
	public func incrMsgRecv(): Unit
}
```

### 2.04 interface GrpcHandler
定义相关统计处理的接口（例如，RPC、连接）。

```cangjie
public interface GrpcHandler {

	/**
     * 传入参数info，执行函数。
     * 参数 info - RPCTagInfo 数据结构，定义 RPC 上下文标记器所需的相关信息
     */
	func tagRPC(info: RPCTagInfo): Unit

	/**
     * 处理RPC统计数据。
     * 参数 stats - RPCStats 数据结构，包含关于RPC的统计信息。
     */
	func handleRPC(stats: RPCStats): Unit

	/**
     * 可以将一些信息附加到给定的上下文中。返回的上下文将用于统计处理。对于conn stats处理，HandleConn中用于此连接的上下文将从返回的上下文派生。
	 * 对于RPC状态处理，
	 *   -在服务器端，HandleRPC中用于此连接上所有RPC的上下文将从返回的上下文派生。
	 *   -在客户端，上下文不是从返回的上下文派生的。
     * 参数 ctInfo - ConnTagInfo 数据结构
     */
	func tagConn(ctInfo: ConnTagInfo): Unit

	/**
     * 处理Conn统计数据。
     * 参数 cs - ConnStats 数据结构
     */
	func handleConn(cs: ConnStats): Unit
}
```

### 2.05 class ConnTagInfo
定义连接上下文标记器所需的相关信息。

```cangjie
public class ConnTagInfo {

    //是相应连接的远程地址。
    public var remoteAddr: SocketAddress

    //是相应连接的本地地址。
    public var localAddr: SocketAddress

    /**
     * 根据可选择参数，创建 ConnTagInfo 实例。
     * 参数 remoteAddr - SocketAddress 数据类型，是相应连接的远程地址
     * 参数 localAddr - SocketAddress 数据类型，是相应连接的本地地址。
     */
    public init(remoteAddr!: SocketAddress = DEFAULT_SADDRESS, localAddr!: SocketAddress = DEFAULT_SADDRESS)

}
```

### 2.06 class RPCTagInfo
定义RPC上下文标记器所需的相关信息。

```cangjie
public class RPCTagInfo {

    //package.service/method格式的RPC方法。
    public var fullMethodName: String = ""

    //此RPC是否为FailFat。此字段仅在客户端有效，在服务器端始终为false。
    public var failFast: Bool = false

    /**
     * 根据可选择参数，创建 RPCTagInfo 实例。
     * 参数 fullMethodName - String 数据类型
     * 参数 failFast - Bool 数据类型，此RPC是否为FailFat
     */
    public init (fullMethodName!: String = "", failFast!: Bool = false) {
        this.fullMethodName = fullMethodName
        this.failFast = failFast
    }

}
```

### 2.07 interface RPCStats
包含关于RPC的统计信息。

```cangjie
public interface RPCStats {
	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	func isClient(): Bool
}
```

### 2.08 class Begin
接口RPCStats的实现类，包含RPC尝试开始时的统计信息。FailFast仅在从客户端开始时有效。

```cangjie
public class Begin <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false

    //是RPC尝试开始的时间。
    public var beginTime: Time = Time.now()

    //指示此RPC是否为FailFast。
    public var failFast: Bool = false

    //指示RPC是否是客户端流式RPC。
    public var isClientStream: Bool = false

    //指示RPC是否为服务器流式RPC。
    public var isServerStream: Bool = false

    //指示此尝试是否是由于透明地重试以前的尝试而启动的。
    public var isTransparentRetryAttempt: Bool = false

    /**
     * 根据可选择参数，创建 Begin 实例。
     * 参数 client - 如果来自客户端，则为 true。
     * 参数 beginTime - Time 数据结构， 是RPC尝试开始的时间
     * 参数 failFast - Bool 数据类型，指示此RPC是否为FailFast
     * 参数 isClientStream - Bool 数据类型，指示RPC是否是客户端流式RPC
     * 参数 isServerStream - Bool 数据类型，指示RPC是否为服务器流式RPC
     * 参数 isTransparentRetryAttempt - Bool 数据结构， 指示此尝试是否是由于透明地重试以前的尝试而启动的
     */
    public init(client!: Bool = false,
                beginTime!: Time = Time.now(),
                failFast!: Bool = false,
                isClientStream!: Bool = false,
                isServerStream!: Bool = false,
                isTransparentRetryAttempt!: Bool = false)

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.09 class InPayload
接口RPCStats的实现类，包含传入有效负载的信息。

```cangjie
public class InPayload <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false
    //原始类型的有效载荷。
    public var payload: Any
    //序列化消息负载。
    public var data: Array<UInt8> = EMPTY_ARRAY_UINT8

    //未压缩数据的长度。
    public var length: Int64 = 0
    //有线数据的长度（压缩、签名、加密）。
    public var wireLength: Int64 = 0

    //收到有效载荷的时间。
    public var recvTime: Time = Time.now()

    /**
     * 根据可选择参数，创建 InPayload 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     * 参数 payload - Any 数据结构，原始类型的有效载荷
     * 参数 data - Array<UInt8> 数据类型，序列化消息负载
     * 参数 length - Int64 数据类型，未压缩数据的长度
     * 参数 wireLength - Int64 数据类型，有线数据的长度（压缩、签名、加密）
     * 参数 recvTime - Time 数据结构，收到有效载荷的时间
     */
    public init(client!: Bool = false,
                payload!: Any,
                data!: Array<UInt8> = EMPTY_ARRAY_UINT8,
                length!: Int64 = 0,
                wireLength!: Int64 = 0,
                recvTime!: Time = Time.now())

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.10 class InHeader
接口RPCStats的实现类，包含收到报头时的统计信息。

```cangjie
public class InHeader <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false
    //头部的有线长度
    public var wireLength: Int64 = 0

    //用于RPC的压缩算法。
    public var compression: String = ""

    //包含接收到的标头元数据。
    public var header: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    /*
     * 以下字段仅在Client为false时有效。
     * 是完整的RPC方法字符串，即/package.service/method。
     */
    public var fullMethod: String = ""
    //相应连接的远程地址。
    public var remoteAddr: SocketAddress = EMPTY_ADDR
    //相应连接的本地地址。
    public var localAddr: SocketAddress = EMPTY_ADDR
    
    /**
     * 根据可选择参数，创建 InHeader 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     * 参数 wireLength - Int64 数据类型，头部的有线长度
     * 参数 compression - String 数据类型，用于RPC的压缩算法
     * 参数 header - HashMap<String, Array<String>> 数据类型，包含接收到的标头元数据
     * 参数 fullMethod - String 数据结构，是完整的RPC方法字符串，即/package.service/method
     * 参数 remoteAddr - SocketAddress 数据类型，相应连接的远程地址
     * 参数 localAddr - SocketAddress 数据结构，相应连接的本地地址
     */
    public init(client!: Bool = false, wireLength!: Int64 = 0, compression!: String = "",
            header!: HashMap<String, Array<String>> = HashMap<String, Array<String>>(),
            fullMethod!: String = "", remoteAddr!: SocketAddress = EMPTY_ADDR,
            localAddr!: SocketAddress = EMPTY_ADDR)

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.11 class InTrailer
接口RPCStats的实现类，包含接收到拖车时的统计信息。

```cangjie
public class InTrailer <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false
    // trailer 的长度。
    public var wireLength: Int64
    //拖车包含从服务器接收的拖车元数据。仅当此InTrailer来自客户端时，此字段才有效。
    public var trailer: HashMap<String, Array<String>>

    /**
     * 根据可选择参数，创建 InTrailer 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     * 参数 wireLength - Int64 数据类型
     * 参数 trailer - HashMap<String, Array<String>> 数据结构
     */
    public init(client!: Bool = false, wireLength!: Int64 = 0,
            trailer!: HashMap<String, Array<String>> = HashMap<String, Array<String>>())

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.12 class OutPayload
接口RPCStats的实现类，包含传出有效负载的信息。

```cangjie
public class OutPayload <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false
    //原始类型的有效载荷。
    public var payload: Any
    //序列化消息负载。
    public var data: Array<UInt8> = EMPTY_ARRAY_UINT8

    //未压缩数据的长度。
    public var length: Int64 = 0
    //有线数据的长度（压缩、签名、加密）。
    public var wireLength: Int64 = 0

    //发送有效载荷的时间。
    public var sentTime: Time = Time.now()

    /**
     * 根据可选择参数，创建 OutPayload 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     * 参数 payload - Any 数据结构，原始类型的有效载荷
     * 参数 data - Array<UInt8> 数据类型，序列化消息负载
     * 参数 length - Int64 数据类型，未压缩数据的长度
     * 参数 wireLength - Int64 数据类型，有线数据的长度（压缩、签名、加密）
     * 参数 sentTime - Time 数据结构，发送有效载荷的时间
     */
    public init(client!: Bool = false,
                payload!: Any,
                data!: Array<UInt8> = EMPTY_ARRAY_UINT8,
                length!: Int64 = 0,
                wireLength!: Int64 = 0,
                sentTime!: Time = Time.now()
    )
    
    /**
     * 根据可选择参数，创建 OutPayload 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     * 参数 msg - Any 数据结构，原始类型的有效载荷
     * 参数 data - Array<UInt8> 数据类型，序列化消息负载；data.size 为 length
     * 参数 payload - Array<UInt8> 数据类型，payload + HEADER_LEN(5)  = wireLength
     * 参数 t - Time 数据结构，发送有效载荷的时间
     */
    public static func getOutPayload(client: Bool, msg: Any, data: Array<UInt8>, payload: Array<UInt8>, t: Time): OutPayload

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.13 class OutHeader
接口RPCStats的实现类，发送标头时包含统计信息。

```cangjie
public class OutHeader <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false
    //用于RPC的压缩算法。
    public var compression: String = ""
    //包含发送的标头元数据。
    public var header: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    /*
     * 以下字段仅在Client为false时有效。
     * 是完整的RPC方法字符串，即/package.service/method。
     */
    public var fullMethod: String = ""
    //相应连接的远程地址。
    public var remoteAddr: SocketAddress = EMPTY_ADDR
    //相应连接的本地地址。
    public var localAddr: SocketAddress = EMPTY_ADDR
    
    /**
     * 根据可选择参数，创建 OutHeader 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     * 参数 compression - String 数据类型，用于RPC的压缩算法
     * 参数 header - HashMap<String, Array<String>> 数据类型，包含发送的标头元数据
     * 参数 fullMethod - String 数据结构，是完整的RPC方法字符串，即/package.service/method
     * 参数 remoteAddr - SocketAddress 数据类型，相应连接的远程地址
     * 参数 localAddr - SocketAddress 数据结构，相应连接的本地地址
     */
    public init(client!: Bool = false, compression!: String = "",
            header!: HashMap<String, Array<String>> = HashMap<String, Array<String>>(),
            fullMethod!: String = "", remoteAddr!: SocketAddress = EMPTY_ADDR,
            localAddr!: SocketAddress = EMPTY_ADDR)

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.14 class OutTrailer
接口RPCStats的实现类，包含发送预告片时的统计信息。

```cangjie
public class OutTrailer <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false
    // trailer 的长度。
    public var wireLength: Int64
    //拖车包含发送给客户端的拖车元数据。此字段仅在该输出尾文件来自服务器端时有效。
    public var trailer: HashMap<String, Array<String>>

    /**
     * 根据可选择参数，创建 OutTrailer 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     * 参数 wireLength - Int64 数据类型
     * 参数 trailer - HashMap<String, Array<String>> 数据结构
     */
    public init(client!: Bool = false, wireLength!: Int64 = 0,
            trailer!: HashMap<String, Array<String>> = HashMap<String, Array<String>>())

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.15 class End
接口RPCStats的实现类，包含RPC结束时的统计信息。

```cangjie
public class End <: RPCStats {
    //如果来自客户端，则客户端为真。
    public var client: Bool = false

    //是RPC尝试开始的时间。
    public var beginTime: Time = Time.now()
    //RPC结束的时间。
    public var endTime: Time = Time.now()
    
    //拖车包含从服务器接收的拖车元数据。此字段仅在该端来自客户端时有效。不推荐：改为在InTrailer中使用拖车。
    public var trailer: HashMap<String, Array<String>>
    //RPC结束时的错误。
    public var error: GrpcError = NULL_ERR

    /**
     * 根据可选择参数，创建 End 实例。
     * 参数 client - 如果来自客户端，则为 true。
     * 参数 beginTime - Time 数据结构，RPC 尝试开始的时间
     * 参数 endTime - Time 数据结构，RPC 结束的时间。
     * 参数 trailer - HashMap<String, Array<String>> 数据类型
     * 参数 error - GrpcError 数据类型
     */
    public init(client!: Bool = false,
                beginTime!: Time = Time.now(),
                endTime!: Time = Time.now(),
                trailer!: HashMap<String, Array<String>> = HashMap<String, Array<String>>(),
                error!: GrpcError = NULL_ERR)

	/**
     * 如果此RPCStats来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果此RPCStats来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.16 interface ConnStats
包含关于连接的统计信息。

```cangjie
public interface ConnStats {
	/**
     * 如果来自客户端，则返回true。
     * 返回值 Bool - Bool 数据结构，如果来自客户端，则返回true。
     */
	func isClient(): Bool
}
```

### 2.17 class ConnBegin
接口ConnStats的实现类，包含连接建立时的状态。

```cangjie
public class ConnBegin <: ConnStats {
    //如果来自客户端，则为真。
    public var client: Bool = false

    /**
     * 根据可选择参数，创建 ConnBegin 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     */
    public init(client!: Bool = false)

	/**
     * 是否来自客户端.
     * 返回值 Bool - Bool 数据结构，如果来自客户端，则返回true
     */
	public func isClient(): Bool
}
```

### 2.18 class ConnEnd
接口ConnStats的实现类，包含连接结束时的状态。

```cangjie
public class ConnEnd <: ConnStats {
    //如果来自客户端，则为真。
    public var client: Bool = false

    /**
     * 根据可选择参数，创建 ConnEnd 实例。
     * 参数 client - 如果来自客户端，则客户端为真
     */
    public init(client!: Bool = false)

	/**
     * 是否来自客户端.
     * 返回值 Bool - Bool 数据结构，如果来自客户端，则返回true
     */
	public func isClient(): Bool
}
```


## 3. util 包
此包主要用于提供grpc的应用中的类和接口.

### 3.01 class ServerParameters
用于在服务器端设置keepalive和max-age参数。

```cangjie
public class ServerParameters {

    //空闲持续时间是从最近一次未完成的RPC数变为零或连接建立起定义的。当前默认值为无穷大。
    public var maxConnectionIdle: Duration = EMPTY_TIME

    //连接在通过发送GoAway关闭之前可能存在的最长时间。
    public var maxConnectionAge: Duration = EMPTY_TIME

    //是MaxConnectionAge之后的一个加法时段，在此时段之后，连接将被强制关闭。
    public var maxConnectionAgeGrace: Duration = EMPTY_TIME

    //经过一段时间后，如果服务器没有看到任何活动，它将ping客户端以查看传输是否仍然有效。如果设置为低于1s，则将使用最小值1s。当前默认值为2小时。
    public var time: Duration = Duration.hour(2)

    //在ping以进行keepalive检查之后，服务器将等待一段时间的超时，如果在此之后没有看到任何活动，则连接将关闭。当前默认值为20秒。
    public var timeout: Duration = Duration.second(20)

    /**
     * 根据可选择参数，创建 ServerParameters 实例。
     * 参数 maxConnectionIdle - Duration 数据结构
     * 参数 maxConnectionAge - Duration 数据结构
     * 参数 maxConnectionAgeGrace - Duration 数据结构
     * 参数 time - Duration 数据结构
     * 参数 timeout - Duration 数据结构
     */
    public init(maxConnectionIdle!: Duration = EMPTY_TIME,
                maxConnectionAge!: Duration = EMPTY_TIME,
                maxConnectionAgeGrace!: Duration = EMPTY_TIME,
                time!: Duration = Duration.hour(2),
                timeout!: Duration = Duration.second(20))
}
```

### 3.02 class EnforcementPolicy
用于在服务器端设置keepalive强制策略。服务器将关闭与违反此策略的客户端的连接。

```cangjie
public class EnforcementPolicy {
    //是客户端在发送保活ping之前应等待的最短时间。当前默认值为5分钟。
    public var minTime: Duration = Duration.minute(5)

    /*
     * 如果为true，则即使在没有活动流（RPC）的情况下，服务器也允许保持活动ping。
     * 如果为false，并且客户端在没有活动流时发送ping，服务器将发送GOAWAY并关闭连接。
     * 默认为false。
     */
    public var permitWithoutStream: Bool = false

    /**
     * 根据可选择参数，创建 EnforcementPolicy 实例。
     * 参数 minTime - Duration 数据结构，是客户端在发送保活 ping 之前应等待的最短时间。当前默认值为5分钟
     * 参数 permitWithoutStream - Bool 数据类型
     */
    public init(minTime!: Duration = Duration.minute(5), permitWithoutStream!: Bool = false)
}
```

### 3.03 class Peer
对等体包含RPC对等体的信息，如地址和身份验证信息。

```cangjie
public class Peer {

    //对等地址。
    public var addr: SocketAddress

    //传输的身份验证信息。如果没有使用传输安全，则为None。
    public var authInfo: Option<AuthInfo> = None

    /**
     * 根据可选择参数，创建 Peer 实例。
     * 参数 addr - SocketAddress 数据结构，对等地址
     * 参数 authInfo - Option<AuthInfo> 数据类型
     */
    public init(addr!: SocketAddress = EMPTY_ADDR, authInfo!: Option<AuthInfo> = None)
}
```


## 示例

### Server端 的使用

#### protobuf 对应的仓颉文件
```cangjie
from std import collection.*
from protobuf import protobuf.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*


public class HelloRequest <: MessageLite {
    private static let s_once = s_newOnce()
    private static var s_unpackers = s_initHashMapTagUnpacker
    private static var s_names = s_initHashMapTagString
    private static var s_nameTags = s_initHashMapStringTag

    static func s_init() {
        s_unpackers = HashMap<Tag, Unpacker>([
            (1, StringUnpacker.instance)
        ])

        s_names = HashMap<Tag, String>([
            (1, "name")
        ])

        s_nameTags = HashMap<String, Tag>([
            ("name", 1)
        ])
    }

    public init() {
        s_once.once(s_init)
        m_unpacker = s_unpackers
        m_names = s_names
        m_nameTags = s_nameTags
        m_proto2 = false
    }

    public func clone() { HelloRequest().m_fieldsClone(this) }

    public prop var name: String {
        get( ) { get(1) }
        set(v) { set(1, v) }
    }
}

extend HelloRequest <: MessageParser<HelloRequest> {
    public static func fromJson(src: JsonObject) { let m = HelloRequest(); m.unpack(src); m }
    public static func fromBytes(src: BytesReader) { let m = HelloRequest(); m.unpack(src); m }
    public static func fromJson(src: JsonReader) { fromJson(src.readObject()) }
    public static func fromJson(src: String) { fromJson(JsonStringReader(src).readObject()) }
    public static func fromBytes(src: Collection<Byte>) { fromBytes(SimpleReader(src)) }
}

public class HelloReply <: MessageLite {
    private static let s_once = s_newOnce()
    private static var s_unpackers = s_initHashMapTagUnpacker
    private static var s_names = s_initHashMapTagString
    private static var s_nameTags = s_initHashMapStringTag

    static func s_init() {
        s_unpackers = HashMap<Tag, Unpacker>([
            (1, StringUnpacker.instance)
        ])

        s_names = HashMap<Tag, String>([
            (1, "message")
        ])

        s_nameTags = HashMap<String, Tag>([
            ("message", 1)
        ])
    }

    public init() {
        s_once.once(s_init)
        m_unpacker = s_unpackers
        m_names = s_names
        m_nameTags = s_nameTags
        m_proto2 = false
    }

    public func clone() { HelloReply().m_fieldsClone(this) }

    public prop var message: String {
        get( ) { get(1) }
        set(v) { set(1, v) }
    }
}

extend HelloReply <: MessageParser<HelloReply> {
    public static func fromJson(src: JsonObject) { let m = HelloReply(); m.unpack(src); m }
    public static func fromBytes(src: BytesReader) { let m = HelloReply(); m.unpack(src); m }
    public static func fromJson(src: JsonReader) { fromJson(src.readObject()) }
    public static func fromJson(src: String) { fromJson(JsonStringReader(src).readObject()) }
    public static func fromBytes(src: Collection<Byte>) { fromBytes(SimpleReader(src)) }
}



//server端
public abstract class GreeterServer <: MessageLite {
	func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	func mustEmbedUnimplementedGreeterServer(): Unit
	public func clone() { this }
}

class UnimplementedGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello not implemented"))
	}
	//public func clone() { this }
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	func mustEmbedUnimplementedGreeterServer(): Unit
}

/*
public class DEFAULT_MESSAGELITE2 <: MessageLite {
    public func clone() { this }
}
*/

func Greeter_SayHello_Handler(srv: MessageLite, dec: (MessageLite) -> GrpcError, interceptor: ?UnaryServerInterceptor): (MessageLite, GrpcError) {
	let inhr: HelloRequest = HelloRequest()

	var err: GrpcError = dec(inhr)
	if (!err.isNull()) {
		return (inhr, err)
	}
	match(interceptor){
		case Some(v) =>
				let info: UnaryServerInfo = UnaryServerInfo(
					server:     srv,
					fullMethod: "/helloworld.Greeter/SayHello"
				)
				println("--------------------------000")
				println("inhr.name = ${inhr.name}")
				println("--------------------------000")
				inhr.name = "dec(inhr)解析到的HelloRequest是空的？？？-----000"
				func handlercs(req: Any): (Any, GrpcError) {
					return (srv as (GreeterServer)).getOrThrow().SayHello((req as HelloRequest).getOrThrow())
					//return srv.SayHello((req as HelloRequest).getOrThrow())
				}
				return v.f(inhr, info, UnaryHandler(handlercs))
		case None =>
				println("--------------------------111")
				println("inhr.name = ${inhr.name}")
				println("--------------------------111")
				//inhr.name = "dec(inhr)解析到的HelloRequest是空的？？？-----111"
				return (srv as (GreeterServer)).getOrThrow().SayHello(inhr)
				//return srv.SayHello(inhr)
	}
}

public func defaultAnyAndServerStreamToGrpcError(any: Any, ss: ServerStream): GrpcError {
    println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------0")
	println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------0")
    if (any is HelloRequest) {
        let hy: HelloRequest = (any as HelloRequest).getOrThrow()
        println("hy.name = ${hy.name}")
    } else if (any is HelloReply) {
		let hy: HelloReply = (any as HelloReply).getOrThrow()
		println("hy.message = hy.message")
	}

	let hr: HelloRequest = HelloRequest()
	hr.name = "测试processStreamingRPC--20221008！仓颉666"
	ss.sendMsg(hr)

	println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------1")
	println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------1")
	return NULL_ERR
}

var Greeter_ServiceDesc = ServiceDesc(
	serviceName: "helloworld.Greeter",
	handlerType: -1,
	methods: [MethodDesc(methodName: "SayHello", handler:  Greeter_SayHello_Handler)],
	//streams: [StreamDesc(streamName: "SayHello", handler:  StreamHandler(defaultAnyAndServerStreamToGrpcError) )],
	metadata: "./helloworld.proto"
)

func registerGreeterServer(s: Server, srv: MessageLite) {
	s.registerService(Greeter_ServiceDesc, srv)
}
```

#### 示例代码
```cangjie
from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from protobuf import protobuf.*

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "测试server端-20220929......哈哈哈哈，测试通了！"
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~0")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1")
		println("测试server端-20220919")
		println("received: hr.name = ${hr.name}")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~2")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~3")
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

main() {
	spawn{ =>
        var ss: SocketServer = SocketServer(TCP,"192.168.122.128" ,50051)
        println("ss=${ss.address}")//192.168.122.128:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
	}
	sleep(10 * 1000 * 1000 * 1000)
	return 0
}
```

运行结果如下：
```
ss=192.168.122.128:50051
--------------------------111
inhr.name = World
--------------------------111
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~0
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1
测试server端-20220919
received: hr.name = World
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~2
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~3
```

### Server端 和 Client端 的联合使用

```cangjie
from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from protobuf import protobuf.*

let strServer: String = "测试server端-20220928......哈哈哈哈，测试通了！"
class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = strServer
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~0")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1")
		println("测试server端-20220919")
		println("received: hr.name = ${hr.name}")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~2")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~3")
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

var port: UInt16 = 0
main() {

	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	port = ss.port

	spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
	}

	sleep(3 * 1000 * 1000 * 1000)

	var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    //var con = dial("192.168.122.1:${port}")//windows
    var con = dial("127.0.0.1:${port}")//linux
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp}")
    println("result: {\"message\": \"Hello World\"}")
    if (!resp.message.contains(strServer)) {
        println(-1)
        return -1
    }
	return 0
}
```

运行结果如下：
```
--------------------------111
inhr.name = World
--------------------------111
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~0
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1
测试server端-20220919
received: hr.name = World
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~2
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~3
result: {message: "测试server端-20220928......哈哈哈哈，测试通了！"}
result: {"message": "Hello World"}
```
