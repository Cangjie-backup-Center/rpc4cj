//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base02.cj     ../utils_test/build_data_common.cj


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

var respStr="测试server端-..哈哈哈哈，测试通了！"
class SubGreeterServer <: GreeterServer {
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func SayHello02(_: HelloRequest): (HelloReply, GrpcError) {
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
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	    ss.bind()
		port = portTrans(ss.localAddress.port)
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let serverIns: Server = Server()
        serverIns.registerService(Greeter_ServiceDesc, SubGreeterServer())
        serverIns.registerService(Greeter_ServiceDesc02, SubGreeterServer())
		spawn{ =>
			var _ : GrpcError = serverIns.serve(lis)
		}
		sleep(Duration.second)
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