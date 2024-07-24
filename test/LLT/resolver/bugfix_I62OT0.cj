// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import protobuf.*
public import std.sync.*
public import std.time.*

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

let strServer: String = "pass"
class ServerTest <: GreeterServer {
    // SayHello implements helloworld.GreeterServer
    public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
        let hy: HelloReply = HelloReply()
        hy.message = strServer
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
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
    }

    sleep(Duration.second)

    var req = HelloRequest()
    var resp = HelloReply()
    var str = "https://www.bing.com/fd/ls/l?IG=1D888B30B79B4912D8830B79B49163DF0D300245D&TYP4912D88879B4912D888B30B79B4912863DF0D30F20245D&TYP4912D888B3B30B79B4912863DF0D30F20245D&TYPE=Event.ClientInst&DATA=%5B%7B%22width%22%3A%221365%22%2C%2E=Event.ClientInst&DATA=%5B%7B%22width%22%3A%221365%22%2C%22T%22%3A%2863DF0D30F20245D&TYPE=Event.ClientInst&DATA=%5B%7B%22width%22%3A%221365%22%2C%22T%22%3A%22CI.Info%22%2C%22TS%22%3A1669343961035%2C%22Name%22%3A%22W%22%2C%22FID%22%3A%22BRW%22%7D%2C%7B%22height%22%3A%22929%22%2C%22T%22%3A%22CI.Info%22%2C%22TS%22%3A1669343961036%2C%22Name%22%3A%22M%22%2C%22FID%22%3A%22BRH%22%7D%2C%7B%22T%22%3A%22CI.Info%22%2C%22TS%22%3A1669343961036%2C%22Name%22%3A%22W%22%2C%22FID%22%3A%22BRResize%22%7D%2C%7B%22AppNS%22%3A%22SERP%22%2C%22K%22%3A%225517.1%22%2C%22Category%22%3A%22CommonControls%22%2C%22AnswerType%22%3A%22LeftGutterWidget%22%2C%22T%22%3A%22CI.LeftGutterModule%22%2C%22TS%22%3A1669343961140%2C%22Name%22%3A%22ContainerToggledon%22%2C%22FID%22%3A%22LGPopDomains%22%7D%5D"
    req.name = str
    println("到这儿了-----0")
    var con = dial("127.0.0.1:${port}")//linux
    try {
        println("到这儿了-----1")
        con.invoke("/helloworld.Greeter/SayHello", req, resp)
    } catch(e: Exception) {
        println(e.message)
        return 1
    }
    return 0
}
