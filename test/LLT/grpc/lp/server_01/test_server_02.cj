// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.io.*
public import protobuf.*
public import net.http.*
public import std.sync.*
public import std.time.*

internal import rpc4cj.grpc.Server as grpcServer

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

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
    public func header(): HttpHeaders {
        return HttpHeaders()
    }
    public func write(_: Array<UInt8>): Unit {}
    public func writeStatusCode(_: Int64): Unit {}
}

var port: UInt16 = 0
main() {

	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
    ss.bind()
    port = portTrans(ss.localAddress.port)

	spawn{ =>
        println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let server: grpcServer = grpcServer()
        //let r: Request = Request(RequestMethod.POST, "127.0.0.1", ByteArrayStream())
        let r: HttpRequest = HttpRequestBuilder().version(HTTP2_0).method("POST").url("127.0.0.1").build()
        let rsp: ResponseWriteStream = aa()
        server.serveHTTP(rsp, r)
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
	}

	sleep(Duration.second)

	var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("127.0.0.1:${port}") //linux
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp}")
    println("result: {\"message\": \"Hello World\"}")

    if (!resp.message.contains(strServer)) {
        println(-1)
        return -1
    }
	return 0
}

func registerGreeterServer(s: grpcServer, srv: MessageLite) {
	s.registerService(Greeter_ServiceDesc, srv)
}
