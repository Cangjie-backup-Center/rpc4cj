// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from rpc4cj import grpc.*
from rpc4cj import resolver.*
from rpc4cj import resolver.manual.*
from protobuf import protobuf.*
from std import sync.*
from std import time.*

from std import collection.*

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
    var s = resolver.State(address: list)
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