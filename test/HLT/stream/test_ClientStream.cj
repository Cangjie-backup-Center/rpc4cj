//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence: ../utils_test/build_data_common.cj


from std import io.*
from std import socket.*
from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from rpc4cj import http2.frame.*
from rpc4cj import http2.hpack.*
from rpc4cj import http2.buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

/*
	public func doStreamRequest(method: String): Unit
    public func newStreamClient(): ClientStream
    public func sendStreamMsg(message: MessageLite): Unit
    public func closeAndRecv(): ReadStream
    public func recv(output: MessageLite): Bool
*/

let strServer: String = "test"
class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = strServer + " ${hr.name}"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class GRPCTest {
    var port: UInt16 = 50051
    var num: Int64 = 30
    var returnFlag: Int64 = -1

    @TestCase   
    func testClientStream01():Unit{
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	    ss.bind()
        port = portTrans(ss.localAddress.port)
        spawn{ =>
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(Duration.second)

        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "passed"
        var con = dial("127.0.0.1:${port}")//linux
        let stream = con.newStreamClient()
        stream.doStreamRequest("/helloworld.Greeter/SayHello")

        let fut: Future<HelloReply> = spawn { =>
            var res = HelloReply()
            while(stream.recv(res)) {
                println(res.message)
            }
            return res
        }

        for (_ in 0..num) {
            stream.sendStreamMsg(req)
        }
        stream.closeSend()

        let res: Option<HelloReply> = fut.get(1000 * 1000 * 1000 * 1000 )
        match (res) {
            case Some(v) => resp = v
            case None => throw Exception("gprc request timeout")
        }
        @Assert((resp.toString().contains("ceshi-stream-")),true)
    }

    @TestCase   
    func testClientStream02():Unit{
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port + 1)
	    ss.bind()
        port = portTrans(ss.localAddress.port)
        spawn{ =>
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(Duration.second)

        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "passed"
        var con = dial("127.0.0.1:${port}")//linux
        var stream = con.newStreamClient()
        try{
            stream.doStreamRequest("")
        }catch(e1:Exception){
            // println("e1 :>> ${e1}")
            returnFlag = 0
        }

        for (_ in 0..num) {
            try{
                stream.sendStreamMsg(req)
             }catch(e2:Exception){
                // println("e2 :>> ${e2}")
                returnFlag = 1
            }
        }
        
        try{
            var readstream = stream.closeAndRecv()
            if (readstream.recv(resp)) {
                println(resp)
            }
         }catch(e3:Exception){
            // println("e3 :>> ${e3}")
            returnFlag = 0
        }
        
        @Assert(returnFlag ,0)
    }

}

public class HelloRequest <: MessageLite & TypedMessage<HelloRequest> {
    private var p_name: Pb3String

    public init(
        name!: String = ""
    ) {
        this.p_name = Pb3String(name)
        m_init()
    }

    public init(src: HelloRequest__Builder) {
        this.p_name = Pb3String(src.name)
        m_init()
    }

    private func m_init() {
        m_innerInit()
    }

    public mut prop name: String { get() { p_name.get() } set(_v) { p_name.set(_v); markDirty() } }

    protected func m_size(): Int64 {
        var _x = 0
        if (!p_name.data.isEmpty()) { _x += 1 + binSize(p_name.data) }
        return _x
    }

    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        if (!p_name.data.isEmpty()) { _x.write(p_name.data.hashCode()) }
        return _x.finish()
    }

    protected func m_isEmpty(): Bool {
        p_name.isEmpty()
    }

    protected func m_clear(): Unit {
        p_name.clear()
    }

    public operator func !=(src: HelloRequest): Bool { !(this == src) }
    public operator func ==(src: HelloRequest): Bool {
        hashCode() == src.hashCode() && size == src.size && unknownFields == src.unknownFields &&
        p_name.data == src.p_name.data
    }

    public func copyFrom(src: HelloRequest): HelloRequest {
        p_name = src.p_name
        m_innerCopyFrom(src)
        return this
    }

    public func clone(): HelloRequest {
        return HelloRequest().copyFrom(this)
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let _x = src.parseTag()
            match (_x[0]) {
                case 1 => p_name.unpack(src)
                case _ => m_unknown(src, _x)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!p_name.data.isEmpty()) { out.append(10); out.packBin(p_name.data) }
        m_unknown(out)
    }

    public func toString(): String {
        var _x = StructPrinter()
        if (!p_name.data.isEmpty()) { _x.append("name", p_name.get()) }
        return _x.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case _x: SimpleWriter => pack(_x) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case _x: SimpleReader => unpack(_x) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func newBuilder() { HelloRequest__Builder() }
    public static func fromBytes(src: Collection<Byte>) { let _x = HelloRequest(); _x.unpack(src); _x }
    public static func fromBytes(src: BytesReader) { let _x = HelloRequest(); _x.unpack(src); _x }
}

public class HelloRequest__Builder {
    public var name: String = ""
    public func setName(name: String) { this.name = name; return this }

    public func build() { HelloRequest(this) }
}

public class HelloReply <: MessageLite & TypedMessage<HelloReply> {
    private var p_message: Pb3String

    public init(
        message!: String = ""
    ) {
        this.p_message = Pb3String(message)
        m_init()
    }

    public init(src: HelloReply__Builder) {
        this.p_message = Pb3String(src.message)
        m_init()
    }

    private func m_init() {
        m_innerInit()
    }

    public mut prop message: String { get() { p_message.get() } set(_v) { p_message.set(_v); markDirty() } }

    protected func m_size(): Int64 {
        var _x = 0
        if (!p_message.data.isEmpty()) { _x += 1 + binSize(p_message.data) }
        return _x
    }

    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        if (!p_message.data.isEmpty()) { _x.write(p_message.data.hashCode()) }
        return _x.finish()
    }

    protected func m_isEmpty(): Bool {
        p_message.isEmpty()
    }

    protected func m_clear(): Unit {
        p_message.clear()
    }

    public operator func !=(src: HelloReply): Bool { !(this == src) }
    public operator func ==(src: HelloReply): Bool {
        hashCode() == src.hashCode() && size == src.size && unknownFields == src.unknownFields &&
        p_message.data == src.p_message.data
    }

    public func copyFrom(src: HelloReply): HelloReply {
        p_message = src.p_message
        m_innerCopyFrom(src)
        return this
    }

    public func clone(): HelloReply {
        return HelloReply().copyFrom(this)
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let _x = src.parseTag()
            match (_x[0]) {
                case 1 => p_message.unpack(src)
                case _ => m_unknown(src, _x)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!p_message.data.isEmpty()) { out.append(10); out.packBin(p_message.data) }
        m_unknown(out)
    }

    public func toString(): String {
        var _x = StructPrinter()
        if (!p_message.data.isEmpty()) { _x.append("message", p_message.get()) }
        return _x.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case _x: SimpleWriter => pack(_x) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case _x: SimpleReader => unpack(_x) case _ => unpack(src) } }

    public static func empty() { HelloReply() }
    public static func newBuilder() { HelloReply__Builder() }
    public static func fromBytes(src: Collection<Byte>) { let _x = HelloReply(); _x.unpack(src); _x }
    public static func fromBytes(src: BytesReader) { let _x = HelloReply(); _x.unpack(src); _x }
}

public class HelloReply__Builder {
    public var message: String = ""
    public func setMessage(message: String) { this.message = message; return this }

    public func build() { HelloReply(this) }
}

//server端
public abstract class GreeterServer <: MessageLite {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	public func mustEmbedUnimplementedGreeterServer(): Unit

    protected func m_size(): Int64 { return 0 }
    protected func m_isEmpty(): Bool { return false }
    protected func m_clear(): Unit {}
    public func unpacki(_: BytesReader): Unit {}
    public func packi(_: BytesWriter): Unit {}
    public func toString(): String { return "" }
    protected func m_hashCode(): Int64 {
        var _x = DefaultHasher()
        return _x.finish()
    }

}


class UnimplementedGreeterServer <: GreeterServer {
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello not implemented"))
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	 func mustEmbedUnimplementedGreeterServer(): Unit
}

public func Greeter_SayHello_Handler(_: Context, srv: MessageLite, dec: (MessageLite) -> GrpcError, interceptor: ?UnaryServerInterceptor): (MessageLite, GrpcError) {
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
    if (any is HelloRequest) {
        let hy: HelloRequest = (any as HelloRequest).getOrThrow()
        println("hy.name = ${hy.name}")
    } else if (any is HelloReply) {
		let hy: HelloReply = (any as HelloReply).getOrThrow()
		println("hy.message = ${hy.message}")
	}
    var num: Int64 = 30
    var arr = ArrayList<String>()
	var resp = HelloReply()
	for (_ in 0..num) {
		ss.recvMsg(resp)
        arr.append(resp.message)
	}

	let hr: HelloRequest = HelloRequest()
	hr.name = "ceshi-stream-"
	ss.sendMsg(hr)
	return NULL_ERR
}

var Greeter_ServiceDesc = ServiceDesc(
	serviceName: "helloworld.Greeter",
	handlerType: -1,
	//methods: [MethodDesc(methodName: "SayHello", handler:  Greeter_SayHello_Handler)],
	streams: [StreamDesc(streamName: "SayHello", handler:  StreamHandler(defaultAnyAndServerStreamToGrpcError) )],
	metadata: "./helloworld.proto"
)

public func registerGreeterServer(s: Server, srv: MessageLite) {
	s.registerService(Greeter_ServiceDesc, srv)
}

