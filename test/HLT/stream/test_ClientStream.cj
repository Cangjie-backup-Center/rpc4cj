//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/protobuf
//dependence: ../utils_test/build_data_common.cj


from std import io.*
from std import socket.*
from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from grpc import http2.frame.*
from grpc import http2.hpack.*
from grpc import http2.buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

/*
	public func doStreamRequest(method: String): Unit
    public func newStreamClient(): ClientStream
    public func sendStreamMsg(message: Message): Unit
    public func closeAndRecv(): ReadStream
    public func recv(output: Message): Bool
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
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port = ss.port
        spawn{ =>
            println("ss=${ss.address}")//127.0.0.1:50051/hello
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(1 * 1000 * 1000 * 1000)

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

        for (i in 0..num) {
            stream.sendStreamMsg(req)
        }
        stream.closeSend()

        let res: Option<HelloReply> = fut.getResult(1000 * 1000 * 1000 * 1000 )
        match (res) {
            case Some(v) => resp = v
            case None => throw Exception("gprc request timeout")
        }
        @Assert((resp.toString().contains("ceshi-stream-")),true)
    }

    @TestCase   
    func testClientStream02():Unit{
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port + 1)
        port = ss.port
        spawn{ =>
            println("ss=${ss.address}")//127.0.0.1:50051/hello
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(1 * 1000 * 1000 * 1000)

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

        for (i in 0..num) {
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

public class HelloRequest <: Message & TypedMessage<HelloRequest> {
    private var p_name = Pb3String()

    public init() {
        m_innerInit()
    }

    public prop var name: String { get() { p_name.get() } set(i_vtmp) { p_name.set(i_vtmp); markDirty() } }

    protected func m_size(): Int64 {
        var i_tmp = 0
        if (!p_name.isEmpty()) { i_tmp += 1 + binSize(p_name.data) }
        return i_tmp
    }

    protected func m_isEmpty(): Bool {
        p_name.isEmpty()
    }

    protected func m_clear(): Unit {
        p_name.clear()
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
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => p_name.unpack(src)
                case _ => m_unknown(src, i_tmp)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!p_name.isEmpty()) { out.append(10); out.packBin(p_name.data) }
        m_unknown(out)
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!p_name.isEmpty()) { i_tmp.append("name", p_name.get()) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
}



public class HelloReply <: Message & TypedMessage<HelloReply> {
    private var p_message = Pb3String()

    public init() {
        m_innerInit()
    }

    public prop var message: String { get() { p_message.get() } set(i_vtmp) { p_message.set(i_vtmp); markDirty() } }

    protected func m_size(): Int64 {
        var i_tmp = 0
        if (!p_message.isEmpty()) { i_tmp += 1 + binSize(p_message.data) }
        return i_tmp
    }

    protected func m_isEmpty(): Bool {
        p_message.isEmpty()
    }

    protected func m_clear(): Unit {
        p_message.clear()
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
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => p_message.unpack(src)
                case _ => m_unknown(src, i_tmp)
            }
        }
        markDirty()
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!p_message.isEmpty()) { out.append(10); out.packBin(p_message.data) }
        m_unknown(out)
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!p_message.isEmpty()) { i_tmp.append("message", p_message.get()) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloReply() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloReply(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloReply(); i_tmp.unpack(src); i_tmp }
}

//server端
public abstract class GreeterServer <: Message {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	public func mustEmbedUnimplementedGreeterServer(): Unit

    protected func m_size(): Int64 { return 0 }
    protected func m_isEmpty(): Bool { return false }
    protected func m_clear(): Unit {}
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
    println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------0")
    if (any is HelloRequest) {
        let hy: HelloRequest = (any as HelloRequest).getOrThrow()
        println("hy.name = ${hy.name}")
    } else if (any is HelloReply) {
		let hy: HelloReply = (any as HelloReply).getOrThrow()
		println("hy.message = hy.message")
	}
    var num: Int64 = 30
    var arr = ArrayList<String>()
	var resp = HelloReply()
	for (i in 0..num) {
		let err: GrpcError = ss.recvMsg(resp)
        arr.append(resp.message)
	}

	let hr: HelloRequest = HelloRequest()
	hr.name = "ceshi-stream-"
	ss.sendMsg(hr)
	println("++++++++++++++++++++++++++start-------------------defaultAnyAndServerStreamToGrpcError-------1")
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

