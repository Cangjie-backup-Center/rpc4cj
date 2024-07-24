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

let strServer: String = "test"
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
        println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
    }

    sleep(Duration.second)

    var req = HelloRequest()
    req.name = "World"
    var con = dial("127.0.0.1:${port}")//linux

    
    let stream = con.newStreamClient()

    stream.doStreamRequest("/helloworld.Greeter/SayHello")

    let fut: Future<String> = spawn { =>
        var recv = HelloReply()
        while(stream.recv(recv)) {
            println(recv.message)
        }
        return "finish"
    }
    
    for (_ in 0..5) {
        stream.sendStreamMsg(req)
    }

    stream.closeSend()

    let res: Option<String> = fut.get(1000 * 1000 * 1000 * 10 )
    match (res) {
        case Some(v) => println(v)
        case None => throw Exception("gprc request timeout")
    }
    return 0
}
