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

public let respStr="Server端正常响应"

class ServerTest <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func SayHello02(hr: HelloRequest): (HelloReply, GrpcError) {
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
        var req = HelloRequest()
        var resp = HelloReply()
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port = ss.port
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        registerGreeterServer(server, ServerTest())
		spawn{ =>
			var aa :GrpcError = server.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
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
