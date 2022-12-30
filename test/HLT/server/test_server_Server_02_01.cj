//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base02.cj     ../utils_test/build_data_common.cj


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

var respStr="测试server端-..哈哈哈哈，测试通了！"
class SubGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func SayHello02(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr+"SayHello02"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ServerTest {
    //注册两个grpc服务
    @TestCase   
    func testRegisterService01():Unit{
        var port: UInt16 = 0
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
		port = ss.port
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let serverIns: Server = Server()
        serverIns.registerService(Greeter_ServiceDesc, SubGreeterServer())
        serverIns.registerService(Greeter_ServiceDesc02, SubGreeterServer())
		spawn{ =>
			var aa :GrpcError = serverIns.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		var req02 = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var resp02 = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")
		con.invoke("/helloworld.Greeter/SayHello", req, resp)
		@Assert(resp.toString(),"{message: \"${respStr}\"}")
		con.invoke("/helloworld.Greeter02/SayHello02", req02, resp02)
		@Assert(resp02.toString(),"{message: \"${respStr}SayHello02\"}")
    }
}