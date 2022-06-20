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
     
    //设置头部元数据                           
    public func SetHeader( md: metadata.MD)
                                
    //发送头部元数据                         
    public func SendHeader(md: metadata.MD) 
                             
    //返回当前服务的方法的字符串信息
    func Method(): string                          
                                
}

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



