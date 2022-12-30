//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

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

public let respStr="测试02"
class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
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
		sleep(1 * 1000 * 1000 * 1000)
		var con:ClientConn = dial("127.0.0.1:${port}")
		con.newAddrConn("127.0.0.1:${port02}")
    }
}
