// DEPENDENCE: ./helloworld.pb.cj ./build_data_common.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj ./build_data_common.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*
public import std.io.*
public import protobuf.*
public import std.time.*
public import std.sync.*

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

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

	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
    ss.bind()
    port = portTrans(ss.localAddress.port)

	spawn{ =>
        println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        var cla01 = Cla_Instance()
        var usi1: UnaryServerInterceptor = cla01.getInstance_UnaryServerInterceptor()
        var usi2: UnaryServerInterceptor = cla01.getInstance_UnaryServerInterceptor()
        var usi3: UnaryServerInterceptor = cla01.getInstance_UnaryServerInterceptor()

        let so1: ServerOption = chainUnaryInterceptor(Array<UnaryServerInterceptor>([usi1, usi2, usi3]))

        var opts = Array<ServerOption>([so1])

        let server: Server = Server.newServer(opts)
        registerGreeterServer2(server, ServerTest())

        server.serve(lis)
	}

	sleep(Duration.second)

    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    //var con = dial("192.168.122.1:${port}")//windows
    var con = dial("127.0.0.1:${port}")//linux
    try {
        con.invoke("/helloworld.Greeter/SayHello", req, resp)
    } catch (e: Exception) {
    	println(e.message)
    	return -1
    }
    println("result: ${resp}")
    println("result: {\"message\": \"Hello World\"}")

    let res: String = "测试processStreamingRPC--20221008！仓颉666"
    if (!resp.message.contains(res)) {
        println(1)
        return 1
    }

    return 0
}

func registerGreeterServer2(s: Server, srv: MessageLite) {
	s.registerService(Greeter_ServiceDesc2, srv)
}