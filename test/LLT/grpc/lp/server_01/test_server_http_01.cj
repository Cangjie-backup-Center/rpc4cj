
// EXEC: cjc %import-path %L %l %f %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import io.*
from protobuf import protobuf.*
from net import http.ResponseWriteStream
from net import http.Header
from net import http.Request
from net import http.RequestMethod

let strServer: String = "测试server端-20221013......哈哈哈哈，测试通了！"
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

class aa <: ResponseWriteStream {
    public func header(): Header {
        return Header()
    }
    public func write(buf: Array<UInt8>): Unit {}
    public func writeStatusCode(statusCode: Int64): Unit {}
}

var port: UInt16 = 0
main() {

	//let ss: SocketServer = SocketServer(TCP, "192.168.122.128", port)
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	port = ss.port

    println("ss=${ss.address}")//127.0.0.1:50051/hello
    let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

    let server: Server = Server()

    var bas: ByteArrayStream = ByteArrayStream()
    let str: String = "测试--serveHTTP--20221022！"
    bas.write(str.toUtf8Array())

    //let r: Request = Request(RequestMethod.POST, "http://192.168.122.128:${port}", bas)
    let r: Request = Request(RequestMethod.POST, "http://127.0.0.1:${port}", bas)
    r.proto = "HTTP/2.0"
    r.protoMajor = 2
    r.protoMinor = 0

    r.header.add("Content-Type", "application/grpc")

    let rsp: ResponseWriteStream = aa()
    server.serveHTTP(rsp, r)
    registerGreeterServer(server, ServerTest())
    spawn{ =>
        server.serve(lis)
	}

	sleep(1 * 1000 * 1000 * 1000)

	var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    println("到这儿了-----0")
    var con = dial("127.0.0.1:${port}")//linux
    println("到这儿了-----1")
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("到这儿了-----2")
    println("result: ${resp}")
    println("result: {\"message\": \"Hello World\"}")

    if (!resp.message.contains(strServer)) {
        println(-1)
        return -1
    }
    println("到这儿了-----3")
    //server.stop()
    //ss.close()
    println("到这儿了-----4")
	return 0
}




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
    }

    public func clone() { this }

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
    }

    public func clone() { this }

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



