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

let strServer: String = "cache test"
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

    println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
    println("port-1 = ${ss.localAddress.port}")

    port = portTrans(ss.localAddress.port)

    println("port-2 = ${port}")
    println("-----------------------------------------0")

    spawn{ =>
        println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let server: Server = Server()
        registerGreeterServer(server, ServerTest())

        println("-----------------------------------------1")

        server.serve(lis)
    }

    sleep(Duration.second)

    println("-----------------------------------------2")

    var retime = getRefreshTime()
    setRefreshTime(retime / 10)
    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("127.0.0.1:${port}")//linux

    println("-----------------------------------------3")

    try {
        //for (i in 0..10) {
            con.invoke("/helloworld.Greeter/SayHello", req, resp)
        //}
    } catch(e: Exception) {
            return 1
    }
    return 0
}
