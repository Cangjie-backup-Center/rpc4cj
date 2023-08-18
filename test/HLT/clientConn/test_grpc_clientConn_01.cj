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

public let respStr="测试server端-..哈哈哈哈，测试通了！"
class ServerTest <: GreeterServer {
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ClientConnTest {
    var port: UInt16 = 0
	let server: Server = Server()
    var req = HelloRequest()
    var resp = HelloReply()
    public override func beforeAll(): Unit {
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
		ss.bind()
		port = portTrans(ss.localAddress.port)
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			registerGreeterServer(server, ServerTest())
			server.serve(lis)
		}
		sleep(Duration.second)
    }

    @TestCase
    func testGetTarget01():Unit{
		var con:ClientConn = dial("127.0.0.1:${port}")
		var target:String = con.getTarget()
		@Assert(target,"127.0.0.1:${port}")
    }

    @Skip
    @TestCase
    func testGetTarget02():Unit{
		sleep(Duration.second)
		var con:ClientConn = dial("localhost:${port}")
		var target:String = con.getTarget()
		@Assert(target,"localhost:${port}")
		req.name = "World"
		con.invoke("/helloworld.Greeter/SayHello", req, resp)
		@Assert(resp.toString(),"{message: \"${respStr}\"}")
    }
}
