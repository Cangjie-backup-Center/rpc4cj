# gRPC

过程远程调用，通过网络调用远程对象，业界主流框架有 gRPC, Apache Thrift, gRPC 需要 http2.0 ,在 ProtoBuf 上增加仓颉语言支持， 然后集成 gRPC 框架，参考 js 封装1614 行。


### 主要类:

#### class Server

主要用于grpc提供服务端相应接口，提供服务注册，服务启动等功能的实现, 服务端需要实现protobuf所定义的服务接口，并将其作为service注册到Server类中，并根据服务端的请求响应相应的service函数。

```cangjie
//表示一个RPC服务的属性规格。
public record ServiceDesc {
    public var ServiceName: String
    public var HandlerThanype: Any
    public var Methods: Array<MethodDesc>
    public var Streams: Array<StreamDesc>
    public var Metadata: Any 
}

//表示传输 RPC 方法的流规范。在注册服务时在服务器上使用，在启动新流时在客户端上使用
type StreamDesc struct {
    public var StreamName: String    
    public var Handler:    StreamHandler 
    public var ServerStreams: bool 
    public var ClientStreams: bool
}

//class serve 服务端主类
public class Server {
    public func init()
    
    //服务注册
    //调用register（）将server与要调用的方法ss绑定,需要检查ss与desc.HandlerThanype对应
    public func RegisterService(desc: ServiceDesc，ss: Any)
    
    //遍历ServiceDesc的Methods和Streams存入server成员变量中
    private func register(sd: ServiceDesc, ss: Any) 
    
    //服务调用
    //启动服务，接受来自Listener监听的请求
    public func Serve(lis:net.Listener)
    
    // 处理原始连接
    private func handleRawConn(lisAddr:String, rawConn: net.Conn)
    
    //通过http2创建一个stream，来收取消息
    private func serveStreams(st transport.ServerTransport): Server
    
    //匹配对应的服务
    private func handleStream(t: transport.ServerTransport, stream:transport.Stream, trInfo: traceInfo)
    
    //处理响应
    public func processUnaryRPC(t: transport.ServerTransport, stream *transport.Stream, info *serviceInfo, md *MethodDesc, trInfo 
          
   //将所有服务链接成一个                      
    public func chainUnaryServerInterceptors(s: Server)
                         
    //发送结果,私有函数处理响应后返回结果
    private func sendResponse(t: transport.ServerTransport, stream: *transport.Stream, msg: interface{}, cp: Compressor, opts *transport.Options, comp: encoding.Compressor)
    
    //停止当前grpc服务                          
    public func stop()
                                
    //停止接受新的服务请求并等待当前服务挂起后停止服务                         
    public func GracefulStop()
                             
    //返回当前服务的方法的字符串信息
    func Method(): string
    
    //返回从服务名称到服务信息的映射。
    //服务名称包括包名称，形式为<package>、<Service>。
    public func GetServiceInfo(): HashMap<String, ServiceInfo>
    
    /*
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
     */
    public func ServeHTTP(w: ResponseWriter, r: Request)
}
```

#### class ServerStream

```
public class ServerStream <: Stream {
    
    /*
     * SetHeader设置头元数据。它可以被多次调用。
     * 多次调用时，将合并所有提供的元数据。
     *  All the metadata will be sent out when one of the following happens:
     *   - ServerStream.SendHeader() is called;
     *   - The first response is sent out;
     *   - An RPC status is sent out (error or success).
     */
    public func SetHeader(md: HashMap<String. String>): String
    
    /*
     * SendHeader发送标头元数据。
     * 将发送由SetHeader（）设置的提供的md和标头。
     * 如果多次调用，则会失败。
     */
    public func SendHeader(md: HashMap<String. String>): String
    
    // SetTrailer设置将随RPC状态一起发送的尾部元数据。多次调用时，将合并所有提供的元数据。
    public func SetTrailer(md: HashMap<String. String>): String
    
    /*
     * SendMsg发送消息。出现错误时，SendMsg中止流，并直接返回错误。
     *  SendMsg blocks until:
     *    - There is sufficient flow control to schedule m with the transport, or
     *    - The stream is done, or
     *    - The stream breaks.
     * SendMsg不会等到客户端收到消息。过早关闭流可能会导致消息丢失。
     * 
     * 让一个goroutine同时调用SendMsg和另一个goroutine同时在同一个流上调用RecVMS是安全的，
     * 但在不同的goroutines中在同一流上调用SendMsg是不安全的。
     */
    public func SendMsg(m: interface{}): String
    
    //RecvMsg阻塞，直到它接收到m中的消息或流完成。当客户端执行CloseSend时，它返回io EOF。对于任何非EOF错误，流将被中止，错误包含RPC状态。
    //让一个goroutine同时调用SendMsg和另一个goroutine同时在同一个流上调用RecVMs是安全的，但在不同的goroutines中在同一流上调用RECVMs是不安全的。
    public func RecvMsg(m: interface{}): String
}
```

#### interface ServerOption
```
// 服务器选项设置诸如凭据、编解码器和保留活动参数等选项。
interface ServerOption {
    func apply(so: serverOptions):Unit
}
```

```

/*
 * 返回一个ServerOption，该选项指定流式RPC的链接拦截器。
 * 第一个拦截器将是最外层的，而最后一个拦截程序将是真正调用的最内层包装器。
 * 通过此方法添加的所有流拦截器将被链接。
 */
public func ChainStreamInterceptor(interceptors ...StreamServerInterceptor): ServerOption

/*
 * 返回一个ServerOption，该选项指定一元RPC的链接拦截器。
 * 第一个拦截器将是最外层的，而最后一个拦截程序将是真正调用的最内层包装器。
 * 通过此方法添加的所有一元拦截器都将被链接。
 */
public func ChainUnaryInterceptor(interceptors ...UnaryServerInterceptor): ServerOption

/*
 * 返回一个ServerOption，该选项设置所有新连接的连接建立超时（包括HTTP/2握手）。
 * 如果未设置，默认值为120秒。
 * 零值或负值将导致立即超时。
 * 实验的
 * 注意：此API是实验性的，可能会在以后的版本中更改或删除。
 */
public func ConnectionTimeout(d: Duration): ServerOption

//返回设置服务器连接凭据的服务器选项。
public func Creds(c: TransportCredentials): ServerOption

/*
 * 返回一个ServerOption，该选项设置用于消息封送和解封送的编解码器。
 * 这将覆盖通过RegisterCodec注册的编解码器的任何内容子类型查找。
 * 不推荐使用：使用encoding.RegisterCodec注册编解码器。服务器将根据传入请求的头自动使用注册的编解码器。
 * 另见
 *  https://github.com/grpc/grpc-go/blob/master/Documentation/encoding.md#using-a-codec。
 * 将在整个1.x。
 */
public func CustomCodec(codec: BaseCodec): ServerOption

/*
 * 返回一个ServerOption，该选项设置用于消息封送和解封送的编解码器。
 * 这将覆盖通过RegisterCodec注册的编解码器的任何内容子类型查找。
 * 请参阅上的内容类型
 *  https://github.com/grpc/grpc/blob/master/doc/PROTOCOL-HTTP2.md#requests更多细节。
 * 另请参阅关于RegisterCodec和CallContentSubtype的文档，以了解编码编解码器和内容子类型之间交互的更多详细信息。
 * 此功能为高级用户提供；首选使用encoding.RegisterCodec注册编解码器。
 * 服务器将根据传入请求的头自动使用注册的编解码器。另见
 *  https://github.com/grpc/grpc-go/blob/master/Documentation/encoding.md#using-a-codec。
 * 将在整个1.x。
 * 实验的
 * 注意：此API是实验性的，可能会在以后的版本中更改或删除。
 */
public func ForceServerCodec(codec: Codec): ServerOption

/*
 * 返回一个ServerOption，用于设置流的动态头表的大小。
 * 实验的
 * 注意：此API是实验性的，可能会在以后的版本中更改或删除。
 */
public func HeaderTableSize(s: UInt32): ServerOption

/*
 * 返回一个ServerOption，该选项设置要创建的所有服务器传输的点击句柄。只能安装一个。
 * 实验的
 * 注意：此API是实验性的，可能会在以后的版本中更改或删除。
 */
public func InTapHandle(h: ServerInHandle): ServerOption

/*
 * 返回设置连接窗口大小的服务器选项。
 * 窗口大小的下限为64K，任何小于该值的值都将被忽略。
 */
public func InitialConnWindowSize(s: Int32): ServerOption

/*
 * 返回一个ServerOption，用于设置流的窗口大小。
 * 窗口大小的下限为64K，任何小于该值的值都将被忽略。
 */
public func InitialWindowSize(s: Int32): ServerOption

//返回为服务器设置keepalive强制策略的ServerOption。
public func KeepaliveEnforcementPolicy(kep: EnforcementPolicy): ServerOption

//返回一个ServerOption，用于设置服务器的keepalive和max age参数。
public func KeepaliveParams(kp: ServerParameters): ServerOption

//返回一个ServerOption，该选项将对每个ServerTransport的并发流数量施加限制。
public func MaxConcurrentStreams(n: UInt32): ServerOption

//返回一个ServerOption，该选项设置服务器准备接受的头列表的最大（未压缩）大小。
public func MaxHeaderListSize(s: UInt32): ServerOption

/*
 * MaxMsgSize返回一个ServerOption，以设置服务器可以接收的最大消息大小（以字节为单位）。
 * 如果未设置，gRPC将使用默认限制。
 * 不推荐使用：改用MaxRecvMsgSize。将在整个1.x。
 */
public func MaxMsgSize(m: Int64): ServerOption

/*
 * 返回服务器选项，以设置服务器可以接收的最大消息大小（以字节为单位）。
 * 如果未设置，gRPC将使用默认的4MB。
 */
public func MaxRecvMsgSize(m: Int64): ServerOption

/*
 * 返回服务器选项，以设置服务器可以发送的最大消息大小（以字节为单位）。
 * 如果未设置，gRPC将使用默认的“math.MaxInt32”。
 */
public func MaxSendMsgSize(m: Int64): ServerOption

/*
 * 返回一个ServerOption，该选项设置应用于处理传入流的工作进程goroutine的数量。
 * 将其设置为零（默认值）将禁用worker并为每个流生成一个新的goroutine。
 * 实验的
 * 注意：此API是实验性的，可能会在以后的版本中更改或删除。
 */
public func NumStreamWorkers(numServerWorkers: UInt32): ServerOption

/*
 * 返回一个ServerOption，该选项设置出站消息的压缩器。
 * 为了向后兼容，所有出站消息都将使用此压缩器发送，而不考虑传入消息压缩。
 * 默认情况下，服务器消息将使用与发送请求消息相同的压缩器发送。
 * 不推荐使用：改用编码寄存器压缩程序。将在整个1.x。
 * ？ - 改用gzip的压缩器
 */
public func RPCCompressor(cp: Compressor): ServerOption

/*
 * 返回一个ServerOption，该选项设置入站消息的解压缩器。
 * 它的优先级高于通过encoding.RegisterCompressor注册的解压缩程序。
 * 不推荐使用：改用编码寄存器压缩程序。将在整个1.x。
 * ？- 改用gzip的解压缩器
 */
public func RPCDecompressor(dc: Decompressor): ServerOption

/*
 * 允许您设置读取缓冲区的大小，这决定了一次读取系统调用最多可以读取多少数据。
 * 此缓冲区的默认值为32KB。
 * Zero将禁用连接的读取缓冲区，以便数据成帧器可以直接访问底层conn。
 */
public func ReadBufferSize(s: Int64): ServerOption

//返回一个ServerOption，用于设置服务器的统计处理程序。
//returns a ServerOption that sets the stats handler for the server.
public func StatsHandler(h: stats.Handler): ServerOption

/*
 * 返回一个ServerOption，该选项设置服务器的StreamServerInterceptor。
 * 只能安装一个流拦截器。
 */
public func StreamInterceptor(i: StreamServerInterceptor): ServerOption

/*
 * 返回设置服务器的UnaryServerInterceptor的ServerOption。
 * 只能安装一个一元拦截器。
 * 多个拦截器的构造（例如链接）可以在调用方实现。
 */
public func UnaryInterceptor(i: UnaryServerInterceptor): ServerOption

/*
 * 返回允许添加自定义未知服务处理程序的ServerOption。
 * 提供的方法是一个bidi-streaming RPC服务处理程序，每当收到未注册服务或方法的请求时，将调用该处理程序，而不是返回“未实现”的gRPC错误。
 * 处理函数和流拦截器（如果设置）可以完全访问ServerStream，包括其上下文。
 */
public func UnknownServiceHandler(streamHandler: StreamHandler): ServerOption


/*
 * 确定在对线路进行写入之前可以批处理多少数据。
 * 该缓冲区的相应内存分配将是保持系统调用低的大小的两倍。
 * 此缓冲区的默认值为32KB。
 * 零将禁用写入缓冲区，以便每次写入都在基础连接上。
 * 注意：发送呼叫可能不会直接转换为写入。
 */
public func WriteBufferSize(s: Int64): ServerOption
```

#### class ServerTransport

```
ServerTransport是所有gRPC服务器端传输实现的通用接口。
方法可以从多个goroutine并发调用，但给定流的Write方法将被串行调用。
interface ServerTransport {
    //HandleStreams使用给定的处理程序接收传入流。
    public func HandleStreams(func(Stream), func(context.Context, string) context.Context)

    //WriteHeader发送给定流的头元数据。不能对所有流调用WriteHeader。
    public func WriteHeader(s: Stream, md: HashMap<String. String>): String
    
    //Write发送给定流的数据。不能对所有流调用Write。
    public func Write(s: Stream, hdr: Array<UInt8>, data: Array<UInt8>, opts: Options): String

    //WriteStatus将流的状态发送给客户端。WriteStatus是对流进行的最后一个调用，并且总是发生。
    public func WriteStatus(s: Stream, status: Int64): String

    //关闭会撕裂传输线。一旦调用，就不应再访问传输。所有挂起的流及其处理程序将异步终止。
    public func Close(): Unit

    //RemoteAddr返回远程网络地址。
    public func RemoteAddr(): net.Addr

    //Drain通知客户端此ServerTransport停止接受新的RPC。
    public func Drain(): Unit

    // IncrMsgSent增加通过此传输发送的消息数。
    public func IncrMsgSent(): Unit

    //IncrMsgRecv增加通过此传输接收的消息数。
    public func IncrMsgRecv(): Unit
}

//serverHandlerTransport是ServerTransport的一个实现，它使用net/HTTP处理程序接口只回复一个gRPC请求（一个HTTP请求）。
//在这一点上，这个http处理程序保证通过http/2说话，因此它能够说出有效的gRPC。
class serverHandlerTransport <: ServerTransport {}

//http2Server使用HTTP2实现ServerTransport接口。
class http2Server <: ServerTransport {}
```

#### class Cilentconn

主要用于grpc提供客户端端相应接口，客户端根据protobuf所定义的参数创建参数数据调用rpc方法，并接收返回值

```cangjie
public interface ClientConnInterface {
    //为了调用服务方法，首先创建一个 gRPC channel 和服务器交互
    public func Dial(target:String)
    
    //执行响应,创建ClientStream用于收发消息
    public func Invoke(method string, con: Cilentconn): Any
}

public class Cilentconn <: ClientConnInterface {
    //客户端等待，直到等到连接状态改变或超时
    public func WaitForStateChange(sourceState:connectivity.State)
    
    //返回当前客户端状态，枚举类型
    public func GetState(): connectivity.State
    
    //解析服务器地址
    private func waitForResolvedAddrs(): Bool
    
    //为经常失败的RPC连接配置负载均衡，
    private func applyFailingLB(sc: serviceconfig.ParseResult)
    
    //为Cilentconn创建一条新的连接
    public func newAddrConn（addr: resolver.Address: addrConn
    
    //移除一条连接
    public func removeAddrConn(ac addrConn): Bool
    
}
```

```cangjie
type Stream interface {
     //收发消息调用http2 transport
    public func sendMsg(m: object): Bool
    //收取消息
    public func RecvMsg(m: object): Bool
}

//收发信息流
public class ClientStream <: Stream {
    //返回从服务器接收到的标头元数据
    public func Header(): metadata.MD
    
    //从服务器返回响应标头数据
    public func Trailer(): metadata.MD
    
    //收发消息调用http2 transport
    public func sendMsg(m: Any): Bool
    
    //http2关闭发送流
    public func CloseSend()
    
    //收取消息
    public func RecvMsg(m: Any): Bool
    
    //关闭流，以 EOF 结束流表示关闭成功
    public func finish()
    
    //重试当前连接
    public func withRetry()
    
    //根据指定的addr和http transport创建newClientStream
    public func newNonRetryClientStream(desc :StreamDesc, method: string, t transport.ClientTransport, ac: addrConn)
}
```

#### class ClientTransport

该类用于数据的网络传输

```cangjie
public class ClientTransport{
    //向指定流发送标头元数据
    public func WriteHeader(s :Stream, md :metadata.MD): Bool

    //向指定流发送标头元数据
    public func Write(s :Stream, hdr :Array<UInt8>, data :Array<UInt8>): Bool

    //将流的状态发送到客户端.
    public func WriteStatus(s :Stream, st :status.Status): Bool

    //关闭当前流的传输.
    public func Close()

    //返回服务器的地址s.
    public func RemoteAddr():net.Addr

    //ServerTransport 停止接受新的 RPC请求.
    public func Drain()

    //增加通过此传输发送的消息数.
    public func IncrMsgSent()

    //增加通过此传输接收到的消息数.
    public func IncrMsgRecv()
}
```



