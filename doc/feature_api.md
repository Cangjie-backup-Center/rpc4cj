## grpc 库

### 介绍
一个高性能、开源和通用的 RPC 框架，基于ProtoBuf(Protocol Buffers) 序列化协议开发，且支持众多开发语言。面向服务端和移动端，基于 HTTP/2 设计，带来诸如双向流、流控、头部压缩、单 TCP 连接上的多复用请求等特。这些特性使得其在移动设备上表现更好，更省电和节省空间占用。

### 1 一元RPC交互方式客户端与服务端的信息通信功能

前置条件：NA    
场景：    
1.提供客户端一元请求发送；    
2.提供服务端一元请求处理。    
约束： NA    
性能： 支持版本几何性能持平    
可靠性： NA    

#### 1.1 客户端一元请求发送

##### 1.1.1 主要接口

```cangjie
public class ClientConn {
    /*
    * 获取当前 clientconn 目标地址
    * 返回值 String - 当前 grpc 的请求目标地址
    */
    public func getTarget(): String

    /*
    * 关闭当前和服务器的连接
    */
    public func close()

    /*
    * 获取当前 grpc 请求状态
    * 返回值 ConState - 当前 grpc 请求状态
    */
    public func getState(): ConState

    /*
    * 添加新的地址目标容器 clientconn 的 conn 属性
    * 参数 String - 要添加目标地址
    */
    public func newAddrConn(addr: String): Unit

    /*
    * 判断当前状态是否等于 sourceState
    * 参数 sourceState - 判断的状态
    * 返回值 Bool - 是否相等
    */
    public func WaitForStateChange(sourceState: ConState): Bool

    /*
    * 获取方法的 MethodConfig 信息
    * 参数 method - 请求方法名
    * 返回值 MethodConfig - 方法配置实例对象
    */
    public func GetMethodConfig(method: String): MethodConfig
}

public enum ConState {

    |IDLE
    |CONNECTING
    |READY
    |TRANSIENT_FAILURE
    |SHUTDOWN
    |INVALID_STATE

    /*
    * 操作符运算 ==
    * 参数 that- 用于比较的其他的 ConState
    * 参数 Bool - 相等返回 true；否则返回 false
    */
    public operator func == (that: ConState): Bool

    /*
    * 操作符运算 !=
    * 参数 that - 用于比较的其他的 ConState
    * 参数 Bool - 不相等返回 true；否则返回 false
    */
    public operator func != (that: ConState): Bool
}

/*
 * 和 grpc 服务器创建连接, 该 api 为 dial 的核心 api
 * 参数 target - 服务器地址
 * 返回值 ClientConn - 返回一个 ClientConn 实例对象
 */
public func dial(target: String): ClientConn

/*
 * 带额外连接参数的 dial
 * 参数 target - 服务器地址
 * 参数 opts - 连接参数 DialOption 列表，目前仅支持 withResolvers
 * 返回值 ClientConn - 返回一个 ClientConn 实例对象
 */
public func dial(target: String, opts: ArrayList<DialOption>): ClientConn

/*
 * 指定 gRPC 是否因非临时拨号错误而失败
 * 参数 bol - 是否启用
 * 返回值 DialOption - 返回的 DialOption
 */
public func failOnNonTempDialError(bol: Bool): DialOption

/*
 * 指定要用作 authority 伪标头的值，并在身份验证握手中用作服务器名称
 * 参数 str - 设置的值
 * 返回值 DialOption - 返回的 DialOption
 */
public func withAuthority(str: String): DialOption

/*
 * 设置在连接失败后使用提供的回退参数。
 * 参数 b - 设置的 BackoffConfig 参数
 * 返回值 DialOption - 返回的 DialOption
 */
public func withBackoffConfig(b: BackoffConfig): DialOption

/*
 * 设置用于连接的回退策略失败后重试次数
 * 参数 bs - 设置的 Strategy
 * 返回值 DialOption - 返回的 DialOption
 */
public func withBackoff(bs: Strategy): DialOption

/*
 * 设置读取缓冲区的大小
 * 参数 s - 设置的大小
 * 返回值 DialOption - 返回的 DialOption
 */
public func withReadBufferSize(s: Int64): DialOption

/*
 * 设置流上初始窗口大小的值
 * 参数 s - 设置的大小
 * 返回值 DialOption - 返回的 DialOption
 */
public func withInitialWindowSize(s: Int32): DialOption

/*
 * 设置连接上初始窗口大小的值
 * 参数 s - 设置的大小
 * 返回值 DialOption - 返回的 DialOption
 */
public func withInitialConnWindowSize(s: Int32): DialOption

/*
 * 设置客户端可以接收的最大消息大小
 * 参数 s - 设置的大小
 * 返回值 DialOption - 返回的 DialOption
 */
public func withMaxMsgSize(s: Int64): DialOption

/*
 * 设置用于消息封送处理和取消封送处理的编解码器
 * 参数 c - 设置的编解码器
 * 返回值 DialOption - 返回的 DialOption
 */
public func withCodec(c: BaseCodec): DialOption

/*
 * 设置使拨号的呼叫者阻塞，直到基础连接启动。
 * 返回值 DialOption - 返回的 DialOption
 */
public func withBlock(): DialOption

/*
 * 确定在网络上执行写入操作之前可以批量处理的数据量
 * 参数 s - 设置的数据量大小
 * 返回值 DialOption - 返回的 DialOption
 */
public func withWriteBufferSize(s: Int64): DialOption

/*
 * 指定所有 RPC 的用户代理字符串
 * 参数 s - 指定的字符串
 * 返回值 DialOption - 返回的 DialOption
 */
public func withUserAgent(s: String): DialOption

/*
 * 配置客户端的超时等待时间
 * 参数 d - 设置等待时间长度
 * 返回值 DialOption - 返回的 DialOption
 */
public func withTimeout(d: Duration): DialOption

/*
 * 使客户端连接返回一个字符串，其中包含最后一个连接错误
 * 返回值 DialOption - 返回的 DialOption
 */
public func withReturnConnectionError(): DialOption

/*
 * 禁止使用此客户端通信的代理
 * 返回值 DialOption - 返回的 DialOption
 */
public func withNoProxy(): DialOption

/*
 * 指定客户端准备的头列表的最大大小
 * 参数 s - 指定的大小
 * 返回值 DialOption - 返回的 DialOption
 */
public func withMaxHeaderListSize(s: UInt32): DialOption

/*
 * 禁用此客户端通讯子的传输安全性
 * 返回值 DialOption - 返回的 DialOption
 */
public func withInsecure(): DialOption

/*
 * 使 gRPC 忽略解析程序提供的任何服务配置
 * 返回值 DialOption - 返回的 DialOption
 */
public func withDisableServiceConfig(): DialOption

/*
 * 禁用重试
 * 返回值 DialOption - 返回的 DialOption
 */
public func withDisableRetry(): DialOption

/*
 * 禁用此客户端康纳的所有子计算机的 LB 通道运行状况检查
 * 返回值 DialOption - 返回的 DialOption
 */
public func withDisableHealthCheck(): DialOption

/*
 * 配置默认服务配置
 * 参数 s - 配置的字符串
 * 返回值 DialOption - 返回的 DialOption
 */
public func withDefaultServiceConfig(s: String): DialOption

/*
 * 配置解析器
 * 参数 rs - 配置的解析器
 * 返回值 DialOption - 返回的 DialOption
 */
public func withResolvers(rs: resolver.Builder): DialOption

/*
 * 配置一元请求拦截器
 * 参数 unary - 配置的一元拦截器
 * 返回值 DialOption - 返回的 DialOption
 */
public func WithUnaryInterceptor(unary: UnaryInvoker): DialOption

/*
 * 配置流式请求拦截器
 * 参数 unary - 配置的流式拦截器
 * 返回值 DialOption - 返回的 DialOption
 */
public func withStreamInterceptor(unary: StreamClientInterceptor): DialOption

/*
 * 返回一个 CallOption，设置客户端可以接收的最大消息大小
 * 参数 m - 设置的大小
 * 返回值 CallOption - 返回的 CallOption
 */
public func maxCallRecvMsgSize(bytes: Int64): CallOption

/*
 * 返回一个 CallOption，该选项将设置用于调用的所有请求和响应消息的编解码器
 * 参数 m - 设置的 BaseCodec
 * 返回值 CallOption - 返回的 CallOption
 */
public func callCustomCodec(codec: BaseCodec): CallOption

/*
 * 为一个请求设置 content-subtype
 * 参数 m - 设置的 contentSubtype 字符串
 * 返回值 CallOption - 返回的 CallOption
 */
public func CallContentSubtype(contentSubtype: String): CallOption

/*
 * 返回一个 CallOption，该选项将设置用于调用的所有请求和响应消息的编解码器
 * 参数 m - 设置的 BaseCodec
 * 返回值 CallOption - 返回的 CallOption
 */
public func forceCodec(codec: BaseCodec): CallOption

/*
 * 返回一个 CallOption，设置客户端可以发送的最大消息大小
 * 参数 m - 设置的消息大小
 * 返回值 CallOption - 返回的 CallOption
 */
public func maxCallSendMsgSize(bytes: Int64): CallOption

/*
 * 限制用于缓冲此 RPC 的请求进行重试的内存量。
 * 参数 m - 设置的重试的内存量大小
 * 返回值 CallOption - 返回的 CallOption
 */
public func maxRetryRPCBufferSize(bytes: Int64): CallOption

/*
 * 设置发送请求时使用的压缩器
 * 参数 m - 设置使用的压缩器
 * 返回值 CallOption - 返回的 CallOption
 */
public func useCompressor(name: String): CallOption

/*
 * 配置在断开的连接或无法访问的服务器上尝试 RPC 时要执行的操作
 * 参数 m - 设置是否启用
 * 返回值 CallOption - 返回的 CallOption
 */
public func waitForReady(waitForReady: Bool): CallOption

/*
 * 配置 PerRPCCredentials 指示用于呼叫的每个 RPC 凭据
 * 参数 m - 设置的 PerRPCCredentials
 * 返回值 CallOption - 返回的 CallOption
 */
public func perRPCCredentials(creds: PerRPCCredentials): CallOption

/**
 * 设置发起 grpc 请求后等待服务器响应的时长，未设置时默认等待2小时。
 * 参数 ns - 设置等待的时间,单位纳秒
 */
public func setGrpcTimeout(ns: Int64): Unit  {
}

/**
 * 设置 grpc 响应的缓存有效期，未设置时默认缓存有效期10000000ns。
 * 参数 ns - 设置缓存有效期,单位纳秒
 */
public func setRefreshTime(ns: Int64): Unit

/**
 * 获取当前 grpc 响应的缓存有效期。
 * 返回值 Int64 - 当前 grpc 响应的缓存有效期，单位纳秒
 */
public func getRefreshTime(): Int64

/**
 * grpc 客户端内部请求发送处理类
 */
public class Http2Client {
    /*
    * 通过 H2ClientConn 发起 grpc 请求，内部接口
    * 参数 target - 目标服务器地址
    * 参数 h2conn - HTTP2 客户端
    * 参数 hdr - grpc 请求头
    * 参数 data - grpc 请求体
    * 返回值 Array<UInt8> - 收到的原始响应数据
    */
    public func write(target: String, h2conn: H2ClientConn, hdr: Array<Byte>, data: Array<Byte>): Array<UInt8>

    /*
    * 从服务器响应中获取原始响应数据，内部接口
    * 参数 resp - HTTP2 服务器响应的 H2Response 对象
    * 返回值 ArrayList<Array<UInt8>> - 收到的原始响应数据
    */
    public func handleResponse(resp: H2Response): Array<UInt8>

    /*
    * 从服务器流式响应中获取原始响应数据，内部接口
    * 参数 resp - HTTP2 服务器响应的流式 H2Response 对象
    * 返回值 ArrayList<Array<UInt8>> - 收到的原始响应数据
    */
    public func handleStreamResponse(resp: H2Response): ArrayList<Array<UInt8>>

    /*
    * 处理 grpc 错误代码，根据错误码抛出响应异常，内部接口
    * 参数 errCode - grpc 标准错误代码字符串
    */
    public func handleError(errCode: String): Unit
}
```

#### 1.2 服务端一元请求处理

##### 1.2.1 主要接口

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
     * 参数 ss - Message 数据结构，可以是实际应用中自行实现的protobuf实现类
     * 注意：参数 ss 在当前版本支持的参数类型为MessageLite，后续版本更迭会修改参数类型为Any
     */
    public func registerService(desc: ServiceDesc, ss: Message): Unit

    /**
     * 接受监听器lis上的传入连接，为每个连接创建一个新的ServerTransport和service 数据处理线程。
     * 在数据处理线程中，读取gRPC请求，然后调用注册的处理程序来回复它们。
     * 当lis接受失败并出现致命错误时，Serve返回。此方法返回时，lis将关闭。
     * 除非调用Stop或GracefulStop，否则Serve将返回非零错误。
     * 参数 ss - GRPCServerSocket 数据结构， 成员变量 ss 中封装 SocketServer/TlsSocketServer
     * 返回值 GrpcError - GrpcError 数据结构，封装错误信息的类
     */
    public func serve(ss: GRPCServerSocket): GrpcError
}
```

#### 1.3 示例

```cangjie
from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from protobuf import protobuf.*

let strServer: String = "test pass！"
class ServerTest <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = strServer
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

	sleep(1 * 1000 * 1000 * 1000)

    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("127.0.0.1:${port}")//linux
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    if (!resp.message.contains(strServer)) {
        println(-1)
        return -1
    }
    println("test pass")
	return 0
}

public class HelloRequest <: Message & TypedMessage<HelloRequest> {
    public var name = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!name.isEmpty()) { i_tmp += 1 + binSize(name) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        name.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        name = ""
        unknownFields.clear()
    }

    public func clone(): HelloRequest {
        let i_tmp = HelloRequest()
        i_tmp.name = name
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => name = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!name.isEmpty()) { out.append(10); out.packBin(name) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!name.isEmpty()) { i_tmp.append("name", name) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloRequest(); i_tmp.unpacki(src); i_tmp }
}

public class HelloReply <: Message & TypedMessage<HelloReply> {
    public var message = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!message.isEmpty()) { i_tmp += 1 + binSize(message) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        message.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        message = ""
        unknownFields.clear()
    }

    public func clone(): HelloReply {
        let i_tmp = HelloReply()
        i_tmp.message = message
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => message = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!message.isEmpty()) { out.append(10); out.packBin(message) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!message.isEmpty()) { i_tmp.append("message", message) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloReply() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloReply(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloReply(); i_tmp.unpacki(src); i_tmp }
}


//server端
public abstract class GreeterServer <: Message {
	func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	func mustEmbedUnimplementedGreeterServer(): Unit

    public prop let size: Int64 {
        get(){ 0 }
    }
    public func clone() { this }
    public func clear(): Unit {}
    public func isEmpty(): Bool { false }
    public func unpacki(src: BytesReader): Unit {}
    public func packi(out: BytesWriter): Unit {}

    public func toString(): String { return "" }

}

class UnimplementedGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello not implemented"))
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	func mustEmbedUnimplementedGreeterServer(): Unit
}

func Greeter_SayHello_Handler(srv: Message, dec: (Message) -> GrpcError, interceptor: ?UnaryServerInterceptor): (Message, GrpcError) {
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

func registerGreeterServer(s: Server, srv: Message) {
	s.registerService(Greeter_ServiceDesc, srv)
}
```

执行结果如下：

```shell
--------------------------111
inhr.name = World
--------------------------111
test pass
```

### 2 客户端流式RPC交互方式客户端与服务端的信息通信功能

前置条件：NA      
场景：    
1.提供客户端流式RPC：客户端用提供的一个数据流写入并发送一系列消息给服务端；    
2.服务端流式RPC：客户端发送一个请求给服务端，可获取一个数据流用来读取一系列消息。    
约束： NA     
性能： 支持版本几何性能持平    
可靠性： NA    

#### 2.1 客户端流式请求发送

##### 2.1.1 主要接口

```cangjie
public class ClientConn {
    /*
    * 创建流式客户端
    * 返回值 ClientStream - 返回一个流式客户端
    */
    public func newStreamClient(): ClientStream
}

public class ClientStream <: GrpcStream {
    /*
    * 指定要请求的服务
    * 参数 method - 要请求的服务
    */
    public func doStreamRequest(method: String): Unit

    /*
    * 发送流数据
    * 参数 message - 要发送的 protobuf 请求对象
    */
    public func sendStreamMsg(message: Message): Unit

    /*
    * 停止发送并开始接收服务器响应
    * 返回值 ReadStream - 返回一个 ReadStream 用于读取接收到的响应数据
    */
    public func closeAndRecv(): ReadStream
}

public class ReadStream {
    /*
    * 从返回流读取 protobuf 对象
    * 参数 output - 用于接收读取到的 protobuf 对象
    * 返回值 Bool - 是否成功读取到，true 为读取成功， false 为未读到数据
    */
    public func recv(output: Message): Bool
}
```

#### 2.2 服务端流式请求处理
服务端流式请求处理不增加新的api接口，在用例中书写注册配置ServiceDesc时，去掉一元配置methods字段，增加流式配置streams字段。

#### 2.3 示例

```cangjie

from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*
from protobuf import protobuf.*

let strServer: String = "20221226abc"

var port: UInt16 = 0
let num: Int64 = 5
main() {
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	port = ss.port

	spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
	}

	sleep(1 * 1000 * 1000 * 1000)

	var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("127.0.0.1:${port}")//linux

    var stream = con.newStreamClient()

    stream.doStreamRequest("/helloworld.Greeter/SayHello")
    for (i in 0..num) {
        req.name = "World-" + i.toString()
    	stream.sendStreamMsg(req)
    }
    var readstream = stream.closeAndRecv()
	while (readstream.recv(resp)) {
		println("client-resp = ${resp}")
	}
  return 0
}

//protobuf 依赖
class ServerTest <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "ceshi-20221227"
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~0")
		println("received: hr.name = ${hr.name}")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1")
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

public class HelloRequest <: Message & TypedMessage<HelloRequest> {
    public var name = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!name.isEmpty()) { i_tmp += 1 + binSize(name) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        name.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        name = ""
        unknownFields.clear()
    }

    public func clone(): HelloRequest {
        let i_tmp = HelloRequest()
        i_tmp.name = name
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => name = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!name.isEmpty()) { out.append(10); out.packBin(name) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!name.isEmpty()) { i_tmp.append("name", name) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloRequest(); i_tmp.unpacki(src); i_tmp }
}

public class HelloReply <: Message & TypedMessage<HelloReply> {
    public var message = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!message.isEmpty()) { i_tmp += 1 + binSize(message) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        message.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        message = ""
        unknownFields.clear()
    }

    public func clone(): HelloReply {
        let i_tmp = HelloReply()
        i_tmp.message = message
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => message = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!message.isEmpty()) { out.append(10); out.packBin(message) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!message.isEmpty()) { i_tmp.append("message", message) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloReply() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloReply(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloReply(); i_tmp.unpacki(src); i_tmp }
}


//server端
public abstract class GreeterServer <: Message {
	func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	func mustEmbedUnimplementedGreeterServer(): Unit

    public prop let size: Int64 {
        get(){ 0 }
    }
    public func clone() { this }
    public func clear(): Unit {}
    public func isEmpty(): Bool { false }
    public func unpacki(src: BytesReader): Unit {}
    public func packi(out: BytesWriter): Unit {}

    public func toString(): String { return "" }

}

class UnimplementedGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello not implemented"))
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	func mustEmbedUnimplementedGreeterServer(): Unit
}

func Greeter_SayHello_Handler(srv: Message, dec: (Message) -> GrpcError, interceptor: ?UnaryServerInterceptor): (Message, GrpcError) {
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
				inhr.name = "dec(inhr)解析到的HelloRequest是空的？？？-----000"
				func handlercs(req: Any): (Any, GrpcError) {
					return (srv as (GreeterServer)).getOrThrow().SayHello((req as HelloRequest).getOrThrow())
				}
				return v.f(inhr, info, UnaryHandler(handlercs))
		case None =>
				return (srv as (GreeterServer)).getOrThrow().SayHello(inhr)
	}
}

public func defaultAnyAndServerStreamToGrpcError(any: Any, ss: ServerStream): GrpcError {
    //println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------0")
    
	if (any is HelloRequest) {
        let hy: HelloRequest = (any as HelloRequest).getOrThrow()
        println("hy.name = ${hy.name}")
    } else if (any is HelloReply) {
		let hy: HelloReply = (any as HelloReply).getOrThrow()
		println("hy.message = hy.message")
	}

	let hr: HelloRequest = HelloRequest()
	for (i in 0..num) {
		hr.name = "ceshi-20221227-stream-" + i.toString()
		ss.sendMsg(hr)
	}
	
	var resp = HelloReply()
	for (i in 0..num) {
		let err: GrpcError = ss.recvMsg(resp)
		println("server-resp = ${resp}")
	}

	//println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------1")
	return NULL_ERR
}

var Greeter_ServiceDesc = ServiceDesc(
	serviceName: "helloworld.Greeter",
	handlerType: -1,
	streams: [StreamDesc(streamName: "SayHello", handler:  StreamHandler(defaultAnyAndServerStreamToGrpcError) )],
	metadata: "./helloworld.proto"
)

func registerGreeterServer(s: Server, srv: Message) {
	s.registerService(Greeter_ServiceDesc, srv)
}
```

执行结果如下：

```shell
server-resp = {message: "World-0"}
server-resp = {message: "World-1"}
server-resp = {message: "World-2"}
server-resp = {message: "World-3"}
server-resp = {message: "World-4"}
client-resp = {message: "ceshi-20221227-stream-0"}
client-resp = {message: "ceshi-20221227-stream-1"}
client-resp = {message: "ceshi-20221227-stream-2"}
client-resp = {message: "ceshi-20221227-stream-3"}
client-resp = {message: "ceshi-20221227-stream-4"}
```

### 3 提供双向流式 RPC交互方式客户端与服务端的信息通信功能

前置条件：NA     
场景：    
1.提供双向流式 RP交互方式：客户端和服务端都可以分别通过一个读写数据流来发送一系列消息；     
2.提供客户端数据请求数据压缩处理；     
3.服务端数据返回数据压缩处理；     
约束：压缩解压缩功能与其他语言不通用     
性能： 支持版本几何性能持平      
可靠性： NA     

#### 3.1 客户端数据请求数据压缩处理

##### 3.1.1 主要接口

```cangjie
public class ClientConn {
    /*
    * 启用默认 zlib 内置压缩器压缩请求数据
    */
    public func useCompressor(): Unit
}
```

#### 3.2 服务端数据返回数据压缩处理
服务端双向流式数据交互，服务端数据返回数据压缩处理，不增加新的api接口。 根据 Client 端的请求头字段 grpc-encoding 判断是否进行数据压缩解压缩处理。 压缩解压缩功能与其他语言不通用。

#### 3.3 示例

```cangjie
from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from protobuf import protobuf.*

let strServer: String = "test pass"
class ServerTest <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = strServer
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

var port: UInt16 = 50051
main() {

	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	port = ss.port

	spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
	}

	sleep(1 * 1000 * 1000 * 1000)

    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"

    var con = dial("127.0.0.1:${port}")//linux
    con.useCompressor()
    con.invoke("/helloworld.Greeter/SayHello",req,resp)
    println(resp)
    return 0
}

public class HelloRequest <: Message & TypedMessage<HelloRequest> {
    public var name = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!name.isEmpty()) { i_tmp += 1 + binSize(name) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        name.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        name = ""
        unknownFields.clear()
    }

    public func clone(): HelloRequest {
        let i_tmp = HelloRequest()
        i_tmp.name = name
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => name = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!name.isEmpty()) { out.append(10); out.packBin(name) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!name.isEmpty()) { i_tmp.append("name", name) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloRequest(); i_tmp.unpacki(src); i_tmp }
}

public class HelloReply <: Message & TypedMessage<HelloReply> {
    public var message = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!message.isEmpty()) { i_tmp += 1 + binSize(message) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        message.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        message = ""
        unknownFields.clear()
    }

    public func clone(): HelloReply {
        let i_tmp = HelloReply()
        i_tmp.message = message
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => message = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!message.isEmpty()) { out.append(10); out.packBin(message) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!message.isEmpty()) { i_tmp.append("message", message) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloReply() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloReply(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloReply(); i_tmp.unpacki(src); i_tmp }
}


//server端
public abstract class GreeterServer <: Message {
	func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	func mustEmbedUnimplementedGreeterServer(): Unit

    public prop let size: Int64 {
        get(){ 0 }
    }
    public func clone() { this }
    public func clear(): Unit {}
    public func isEmpty(): Bool { false }
    public func unpacki(src: BytesReader): Unit {}
    public func packi(out: BytesWriter): Unit {}

    public func toString(): String { return "" }

}

class UnimplementedGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello not implemented"))
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	func mustEmbedUnimplementedGreeterServer(): Unit
}

func Greeter_SayHello_Handler(srv: Message, dec: (Message) -> GrpcError, interceptor: ?UnaryServerInterceptor): (Message, GrpcError) {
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
    //println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------0")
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

	//println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------1")
	return NULL_ERR
}

var Greeter_ServiceDesc = ServiceDesc(
	serviceName: "helloworld.Greeter",
	handlerType: -1,
	//methods: [MethodDesc(methodName: "SayHello", handler:  Greeter_SayHello_Handler)],
	streams: [StreamDesc(streamName: "SayHello", handler:  StreamHandler(defaultAnyAndServerStreamToGrpcError) )],
	metadata: "./helloworld.proto"
)

func registerGreeterServer(s: Server, srv: Message) {
	s.registerService(Greeter_ServiceDesc, srv)
}
```

执行结果如下：

```shell
{message: "测试processStreamingRPC--20221008！仓颉666"}
```

### 4 提供gPPC配置功能

前置条件：NA      
场景：   
1.提供服务端请求拦截器；   
2.服务端请求拦截器；    
3.服务器启动选项控制。    
约束：支持的拦截包括对请求方法名，请求信息和返回值信息的拦截    
性能： 支持版本几何性能持平    
可靠性： NA    

#### 4.1 客户端请求拦截器

实现拦截器接口，调用对应函数，对客户设置拦截器。

##### 4.1.1 主要接口

```cangjie
public interface UnaryInvoker {
    /*
    * 拦截一元 inkove 请求
    * 参数 method - 请求的 grpc 方法名
    * 参数 req - 请求的参数
    * 参数 resp - 请求的返回值
    */
    func orderUnaryClientInterceptor(method: String, req: Message, resp: Message): Unit
}

public interface StreamClientInterceptor {
    /*
    * 拦截客户端流式请求方法名
    * 参数 method - 请求的 grpc 方法名
    */
    func orderStreamClientInterceptor(method: String): Unit

    /*
    * 拦截客户端流式请求参数
    * 参数 req - 请求的参数
    */
    func orderStreamClientInterceptorReq(req: Message): Unit

    /*
    * 拦截客户端流式请求返回值
    * 参数 resp - 请求的返回值
    */
    func orderStreamClientInterceptorResp(resp: Message): Unit
}
```

#### 4.2 服务端请求拦截器
调用对应函数，对服务器选项设置流拦截器，一元拦截器。

##### 4.2.1 主要接口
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
```

#### 4.3 服务器启动选项控制
调用对应函数，对服务器选项设置诸如凭据、编解码器和保留活动参数等选项进行赋值。

##### 4.3.1 主要接口
```cangjie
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
 * 返回一个 ServerOption，该选项设置用于消息封送和解封送的编解码器。
 * 这将覆盖通过RegisterCodec注册的编解码器的任何内容子类型查找。
 * 不推荐使用：使用encoding.RegisterCodec注册编解码器。服务器将根据传入请求的头自动使用注册的编解码器。
 * 参数 codec - BaseCodec 数据类型
 * 返回值 ServerOption - 接口类型，返回为服务器连接设置凭据的ServerOption。
 */
public func customCodec(codec: BaseCodec): ServerOption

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

#### 4.4 示例

```cangjie
from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from protobuf import protobuf.*

let strServer: String = "World"
class ServerTest <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = strServer
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

var port: UInt16 = 50052
main() {

	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	port = ss.port

	spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let ssi1: StreamServerInterceptor = getInstance_StreamServerInterceptor()
        let so1: ServerOption = streamInterceptor(ssi1)

        var opts: Array<ServerOption> = Array<ServerOption>([so1])

        let server: Server = Server.newServer(opts)
        registerGreeterServer(server, ServerTest())

        server.serve(lis)
	}

	sleep(1 * 1000 * 1000 * 1000)

	var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"

    var opts = ArrayList<DialOption>()
    opts.append(WithUnaryInterceptor(unary()))

    var con = dial("127.0.0.1:${port}",opts )//linux
    con.invoke("/helloworld.Greeter/SayHello",req,resp)
    return 0
}

func funcIns_StreamServerInterceptor(any: Any,serverStream: ServerStream, streamServerInfo: StreamServerInfo ,streamHandler: StreamHandler): GrpcError {
    println("测试流式拦截器调用！")
    return GrpcError()
}

public  func getInstance_StreamServerInterceptor(): StreamServerInterceptor{
    return StreamServerInterceptor(funcIns_StreamServerInterceptor)
}

class unary <: UnaryInvoker {
    public func orderUnaryClientInterceptor(method: String, req: Message, resp: Message): Unit {
        if (method == "/helloworld.Greeter/SayHello") {
            println(method)
            println("method ok")
        } else {
            throw Exception("error method")
        }
        var r = (req as HelloRequest).getOrThrow()
        if (r.name == "World") {
            println(r.name)
            println("request ok")  
        } else {
            throw Exception("error method")
        }
    }
}


public class HelloRequest <: Message & TypedMessage<HelloRequest> {
    public var name = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!name.isEmpty()) { i_tmp += 1 + binSize(name) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        name.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        name = ""
        unknownFields.clear()
    }

    public func clone(): HelloRequest {
        let i_tmp = HelloRequest()
        i_tmp.name = name
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => name = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!name.isEmpty()) { out.append(10); out.packBin(name) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!name.isEmpty()) { i_tmp.append("name", name) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloRequest(); i_tmp.unpacki(src); i_tmp }
}

public class HelloReply <: Message & TypedMessage<HelloReply> {
    public var message = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!message.isEmpty()) { i_tmp += 1 + binSize(message) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        message.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        message = ""
        unknownFields.clear()
    }

    public func clone(): HelloReply {
        let i_tmp = HelloReply()
        i_tmp.message = message
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => message = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!message.isEmpty()) { out.append(10); out.packBin(message) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!message.isEmpty()) { i_tmp.append("message", message) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloReply() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloReply(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloReply(); i_tmp.unpacki(src); i_tmp }
}


//server端
public abstract class GreeterServer <: Message {
	func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	func mustEmbedUnimplementedGreeterServer(): Unit

    public prop let size: Int64 {
        get(){ 0 }
    }
    public func clone() { this }
    public func clear(): Unit {}
    public func isEmpty(): Bool { false }
    public func unpacki(src: BytesReader): Unit {}
    public func packi(out: BytesWriter): Unit {}

    public func toString(): String { return "" }

}

class UnimplementedGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello not implemented"))
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	func mustEmbedUnimplementedGreeterServer(): Unit
}

func Greeter_SayHello_Handler(srv: Message, dec: (Message) -> GrpcError, interceptor: ?UnaryServerInterceptor): (Message, GrpcError) {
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
    //println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------0")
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

	//println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------1")
	return NULL_ERR
}

var Greeter_ServiceDesc = ServiceDesc(
	serviceName: "helloworld.Greeter",
	handlerType: -1,
	//methods: [MethodDesc(methodName: "SayHello", handler:  Greeter_SayHello_Handler)],
	streams: [StreamDesc(streamName: "SayHello", handler:  StreamHandler(defaultAnyAndServerStreamToGrpcError) )],
	metadata: "./helloworld.proto"
)

func registerGreeterServer(s: Server, srv: Message) {
	s.registerService(Greeter_ServiceDesc, srv)
}
```

执行结果如下：

```shell
测试流式拦截器调用！
/helloworld.Greeter/SayHello
method ok
World
request ok
```

### 5 提供域名解析功能

前置条件：NA      
场景：    
1.实现一个内置dns解析器，作为grpc中的默认解析器安装和包传递实现了传递解析程序，把域名转换成为网络可以识别的IP地址；            
2.允许自定义了一个解析程序，可用于将解析的地址手动发送到ClientConn，允许用户添加自定义域名器。      
约束： NA       
性能： 支持版本几何性能持平      
可靠性： NA     

#### 5.1 域名解析

#### 5.1.1 主要接口

```cangjie
public struct Address {
    public var addr: String
    public var serverName: String
    public var addrType: UInt8
    public var attributes: attributes.Attributes<Int64,String>

    /**
     * 判断是否和另一个 Address 的所有值是否相等
     * 参数 o - 要对比的另一个 Address 的所有值
     * 返回值 Bool - 值是否相等
     */
    public func equal(o: Address): Bool {
}

/**
 * 创建一个 Attributes<K,V>
 * 参数 key - 一个 key 值，该类型必须 实现了Hashable和Equatable<K>
 * 参数 value - 一个 value 值，该类型必须 实现了Equatable<V>
 * 返回值 Bool - 值是否相等
 */
public func new<K,V>(key: K, value: V): Attributes<K,V> where K <: Hashable & Equatable<K>, V <: Equatable<V>

/**
 * 创建一个空 AddressMap 对象
 * 返回值 AddressMap - 返回一个空 AddressMap 对象
 */
public func newAddressMap(): AddressMap

public class AddressMap {
    /**
     * 设置一个 Address
     * 参数 addr - 设置的 Address
     * 参数 value - 设置对应的字符串值
     */
     public func set(addr: Address, value: String): Unit

    /**
     * 获取 Address 对应的值
     * 参数 addr - 要获取的 Address
     * 返回值 (String, Bool) - 值和是否成功获取
     */
     public func get(addr: Address): (String, Bool)

    /**
     * 移除一个 Address
     * 参数 addr - 要删除 Address
     */
     public func delete(addr: Address): Unit

    /**
     * 当前存入的 Address 数量
     * 返回值 Int64 - 返回大小
     */
     public func len(): Int64

    /**
     * 获取所有的 Address
     * 返回值 ArrayList<Address> - 返回 Address 列表
     */
     public func keys(): ArrayList<Address>
}

/**
 * 设置默认解析头
 * 参数 scheme - 设置默认解析头字符串
 */
public func setDefaultScheme(scheme: String)

/**
 * 获取默认解析头
 * 返回值 String - 返回当前解析头
 */
public func getDefaultScheme(): String

/**
 * 将一个构造器 Builder 注册进系统
 * 参数 b - 要注册的构造器
 */
public func register(b: Builder): Unit

/**
 * 根据解析获取一个构造器
 * 参数 scheme - 解析头字符串
 * 返回值 Builder - 返回对应的构造器，没有获取到则内部抛出异常
 */
public func get(scheme: String): Builder

/**
 * 根据解析头取消构造器的注册
 * 参数 scheme - 解析头字符串
 */
public func unregisterForTesting(scheme: String): Unit

/*
 * 配置解析器
 * 参数 rs - 配置的解析器
 * 返回值 DialOption - 返回的 DialOption
 */
public func withResolvers(rs: resolver.Builder): DialOption

/**
 * 获取内置的 dns 解析器 Builder 用于设置域名解析。
 * 返回值 resolver.Builder - 返回一个 dns 解析器
 */
public func newDnsBuilder(): resolver.Builder

/**
 * 通过 scheme 名创建一个空 Resolver 对象。
 * 返回值 Resolver - 返回一个空 Resolver 对象
 */
public func newBuilderWithScheme(scheme: String): Resolver

public open class ManualResolver <: resolver.Builder & resolver.Resolver {
    /**
     * 初始化状态
     * 参数 scheme - 解析头字符串
     */
     public func initialState(s: resolver.State)

    /**
     * 传入解析的目标，构造解析器
     * 参数 target - 解析目标
     * 返回值 resolver.Resolver - 返回对应的解析器
     * 返回值 GrpcError - 返回错误信息
     */
     public func build(target: resolver.Target): (resolver.Resolver, GrpcError)

    /**
     * 返回当前解析器的头
     * 参数 String - 返回解析头字符串
     */
     public func scheme(): String

    /**
     * 用户传入自定义参数做自定义解析
     * 参数 o - ResolveNowOptions 类型的自定义参数
     */
     public func resolveNow(o: resolver.ResolveNowOptions): Unit

    /**
     * 调用用户自定义的 ClientConn 的 close
     */
     public func close(): Unit

    /**
     * 调用用户自定义的 ClientConn 的 updateState
     * 参数 resolver.State - 要处理的 State
     * 返回值 GrpcError - 返回一个 GrpcError
     */
     public func updateState(s: resolver.State): GrpcError

    /**
     * 处理 grpc 错误，调用用户自定义的 ClientConn 的 reportError
     * 参数 err - 要处理的 GrpcError
     */
     public func reportError(err: GrpcError): Unit
}
```

#### 5.2 示例

```cangjie
from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from grpc import resolver.*
from grpc import resolver.dns.*

var port: UInt16 = 0
main() {
    let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
    port = ss.port
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
    }
    sleep(3 * 1000 * 1000 * 1000)
    try{
        var con = dial("passthrough:///127.0.0.1:${port}")//reslove localhost with
    } catch (e: Exception) {
          println("reslove failed")
          return 1
    }
    println("reslove pass")
    return 0
}
```

执行结果如下：

```shell
reslove pass
```
