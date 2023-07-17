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

public let respStr="Server端正常响应"

class ServerTest <: GreeterServer {
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func SayHello02(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}
@Test
public class ClientConnTest {
    //GetMethodConfig没有入参方法
    @TestCase
    func testGetMethodConfig01():Unit{
        var port: UInt16 = 0
        let server: Server = Server()
        // var req = HelloRequest()
        // var resp = HelloReply()
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port = ss.port
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        registerGreeterServer(server, ServerTest())
		spawn{ =>
			var _ :GrpcError = server.serve(lis)
		}
		sleep(Duration.second)
		var con:ClientConn = dial("127.0.0.1:${port}")
		var flag=1
		try{
		   con.GetMethodConfig("hello")
		}catch(e:Exception){
		   if(e.toString().contains("hello not found")){
		       flag=0
		   }
		}
		@Assert(flag,0)
    }
}
