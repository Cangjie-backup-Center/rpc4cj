// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.grpc.*
public import rpc4cj.resolver.*
public import rpc4cj.resolver.manual.*
public import protobuf.*
public import std.sync.*
public import std.time.*

public import std.collection.*

internal import rpc4cj.resolver.State as resolverState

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


    var r: ManualResolver = newBuilderWithScheme("test")
    var list = ArrayList<Address>()
    var addr1 = Address()
    addr1.addr = "127.0.0.1:${port}"
    list.append(addr1)
    var s = resolverState(address: list)
    r.initialState(s)
    var dialOption =  ArrayList<DialOption>()
    dialOption.append(withResolvers(r))
    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "post"
    try {
        var con = dial("test:///dasdgha", dialOption)
        con.invoke("/helloworld.Greeter/SayHello", req, resp)
    } catch (e: Exception) {
        println(e)
        return 1
    }
    if (resp.message == "pass") {
        return 0
    }
    return 1
}