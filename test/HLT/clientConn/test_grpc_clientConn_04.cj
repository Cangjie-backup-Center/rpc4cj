//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

from std import io.*
from std import socket.*
from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from rpc4cj import http2.frame.*
from rpc4cj import http2.hpack.*
from rpc4cj import http2.buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

public let respStr="测试02"
class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}
class ServerTest02 <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ClientConnTest {
    //
    @TestCase
    func testNewAddrConn01():Unit{
        var port: UInt16 = 0
        var port02: UInt16 = 0
        let server: Server = Server()
        let server02: Server = Server()
        var req = HelloRequest()
        var resp = HelloReply()
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        let ss02: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port = ss.port
        port02 = ss02.port
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        registerGreeterServer(server, ServerTest())
		spawn{ =>
			server.serve(lis)
		}
		sleep(Duration.second)
		var con:ClientConn = dial("127.0.0.1:${port}")
		con.newAddrConn("127.0.0.1:${port02}")
    }
}
