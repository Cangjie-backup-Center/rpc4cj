//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:./helloworld.pb.cj  ../utils_test/build_data_common.cj


from std import io.*
from std import socket.*
from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from http2 import frame.*
from http2 import hpack.*
from http2 import buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

/*
	public func doStreamRequest(method: String): Unit
    public func newStreamClient(): ClientStream
    public func sendStreamMsg(message: MessageLite): Unit
    public func closeAndRecv(): ReadStream
    public func recv(output: MessageLite): Bool
    public func withStreamInterceptor(unary: StreamClientInterceptor): DialOption
*/

let strServer: String = "test"
class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = strServer + " ${hr.name}"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}


@Test
public class GRPCTest {
    var port: UInt16 = 50051
    var num: Int64 = 30

    @TestCase   
    func testStreamBidirectional01():Unit{
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port = ss.port
        spawn{ =>
            println("ss=${ss.address}")//127.0.0.1:50051/hello
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(1 * 1000 * 1000 * 1000)

        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "passed"
        var con = dial("127.0.0.1:${port}")//linux
        var stream = con.newStreamClient()

        stream.doStreamRequest("/helloworld.Greeter/SayHello")
        for (i in 0..num) {
            stream.sendStreamMsg(req)
        }
        var readstream = stream.closeAndRecv()
	    for (i in 0..num) {
            if (readstream.recv(resp)) {
                println(resp)
            }
	    }
    }
}