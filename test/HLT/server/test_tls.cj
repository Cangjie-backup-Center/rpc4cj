//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//data_file:../utils_test/example-cert.pem
//data_file:../utils_test/example-key.pem
//data_file:../utils_test/example-cert_e.pem
//data_file:../utils_test/example-key_e.pem

from std import socket.*
from std import io.*
from std import collection.*
from net import tls.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from protobuf import protobuf.*

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "test tls success yeah！"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class TlsTest {
    var port: UInt16 = 50051
    // var port: UInt16 = 0
    var returnFlag: Int64 = 0

    @TestCase
    func test_TLS_01():Unit{
        var cfgs = TlsServerConfig("../utils_test/example-cert.pem","../utils_test/example-key.pem")
        // cfgs.alpnList = ["h2", "http/1.1"]
        cfgs.alpnList = ["h2"]
        let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfgs)
        port = ss.port
        spawn{ =>
            // println("ss=${ss.address}")//127.0.0.1:50051/hello
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcTlsS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(1 * 1000 * 1000 * 1000)
        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "World"
        var cfg = TlsClientConfig("../utils_test/example-cert.pem")
        cfg.alpnList = ["h2"]
        cfg.verifyMode = VerifyNone
        try {
            var con = dial("127.0.0.1:${port}", cfg: cfg)//linux
            sleep(1 * 1000 * 1000 * 1000)
            con.invoke("/helloworld.Greeter/SayHello", req, resp)
        } catch(e: Exception) {
            returnFlag = 1
        }
        @Assert(resp.toString() ,"{message: \"test tls success yeah！\"}")
        @Assert(returnFlag ,0)
    }

    @TestCase
    func test_TLS_02():Unit{
        port = 50052
        returnFlag = -1
        var cfgs = TlsServerConfig("../utils_test/example-cert.pem","../utils_test/example-key_e.pem")
        cfgs.alpnList = ["h2"]
        try{
            let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfgs)
            port = ss.port
            spawn{ =>
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcTlsS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
            }
        }catch(e1:Exception){
            @Assert(e1.toString() ,"TlsException: Failed to set the private key file(../utils_test/example-key_e.pem).")
            returnFlag = 0
        }
        /* ########################################################################### */
        var cfgs_2 = TlsServerConfig("../utils_test/example-cert_e.pem","../utils_test/example-key.pem")
        cfgs.alpnList = ["h2"]
        try{
            let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfgs_2)
            port = ss.port
            spawn{ =>
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcTlsS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
            }
        }catch(e2:Exception){
            @Assert(e2.toString() ,"TlsException: Failed to set the certificate chain file(../utils_test/example-cert_e.pem).")
        }
        sleep(1 * 1000 * 1000 * 1000)
        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "World"
        var cfg = TlsClientConfig("../utils_test/example-cert.pem")
        cfg.alpnList = ["h2"]
        cfg.verifyMode = VerifyNone
        try {
            var con = dial("127.0.0.1:${port}", cfg: cfg)//linux
            sleep(1 * 1000 * 1000 * 1000)
            con.invoke("/helloworld.Greeter/SayHello", req, resp)
        } catch(e3: Exception) {
            // println("e:>>>>>> ${e3}")
            @Assert(e3.toString() ,"Exception: connect failed")
            returnFlag = 0
        }
        @Assert(resp.toString() ,"{}")
        @Assert(returnFlag ,0)
    }

    @TestCase
    func test_TLS_03():Unit{
        port = 50053
        returnFlag = 0
        var cfgs = TlsServerConfig("../utils_test/example-cert.pem","../utils_test/example-key.pem")
        // cfgs.alpnList = ["h1", "http/2.0"]
        cfgs.alpnList = ["h2"] // h2:tls安全协议
        let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfgs)
        port = ss.port
        spawn{ =>
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcTlsS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(1 * 1000 * 1000 * 1000)
        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "World"
        try {
        var cfg = TlsClientConfig("../utils_test/example-cert_e.pem")
        cfg.alpnList = ["h2", "http/2.0"]
        cfg.verifyMode = VerifyNone  // 客户端不校验
            var con = dial("127.0.0.1:${port}", cfg: cfg)//linux
            sleep(1 * 1000 * 1000 * 1000)
            con.invoke("/helloworld.Greeter/SayHello", req, resp)
        } catch(e2: Exception) {
            println("e2: ${e2}")
            returnFlag = 2
        }
        // println("result_3: ${resp}")
        @Assert(resp.toString() ,"{message: \"test tls success yeah！\"}")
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
	func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	func mustEmbedUnimplementedGreeterServer(): Unit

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
	//public func clone() { this }
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	func mustEmbedUnimplementedGreeterServer(): Unit
}

/*
public class DEFAULT_MESSAGELITE2 <: Message {
    public func clone() { this }
}
*/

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
