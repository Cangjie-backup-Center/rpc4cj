// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
public import std.sync.*
public import std.time.*
public import std.socket.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import protobuf.*

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

let strServer: String = "测试header"
class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(ctx: Context, hr: HelloRequest): (HelloReply, GrpcError) {
		var (md,ok) = fromIncomingContext(ctx)
		if (ok) {
			for((k,v) in md) {
               println("key = ${k}, val = ${v}")
			}
		}

		let hy: HelloReply = HelloReply()
		hy.message = strServer
		println("received: hr.name = ${hr.name}")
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

        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
	}

		sleep(Duration.second)

	var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("127.0.0.1:${port}")//linux
	var md = MetaData()
	md.pairs( ArrayList<String>("header1","data1","header2","data2"))
    con.invoke("/helloworld.Greeter/SayHello", req, resp, md: md)
    println("result: ${resp}")
    if (!resp.message.contains(strServer)) {
        println(-1)
        return -1
    }
	return 0
}

var Greeter_ServiceDesc = ServiceDesc(
	serviceName: "helloworld.Greeter",
	handlerType: -1,
	methods: [MethodDesc(methodName: "SayHello", handler:  Greeter_SayHello_Handler)],
	metadata: "./helloworld.proto"
)

func registerGreeterServer(s: Server, srv: MessageLite) {
	s.registerService(Greeter_ServiceDesc, srv)
}

