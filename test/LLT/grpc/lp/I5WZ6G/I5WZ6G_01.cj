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

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "测试server端-20220928......哈哈哈哈，测试通了！"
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
	port = ss.localAddress.port

	try{
        println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        var cla01 = Cla_Instance()
        var unaryInterceptor01=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        var unaryInterceptor02=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        var unaryInterceptor03=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        var unaryInterceptor04=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        var unaryInterceptor05=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        var unaryInterceptor06=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        var unaryInterceptor07=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        var opts=Array<ServerOption>([unaryInterceptor01,unaryInterceptor02,unaryInterceptor03,unaryInterceptor04,unaryInterceptor05,unaryInterceptor06,unaryInterceptor07])
        //var opts=Array<ServerOption>([unaryInterceptor01])

        let server: Server = Server.newServer(opts)
        registerGreeterServer(server, ServerTest())

        server.serve(lis)
	} catch (e: Exception) {
	    return 0
	}

	return -1
}

func registerGreeterServer(s: Server, srv: MessageLite) {
	s.registerService(Greeter_ServiceDesc, srv)
}

