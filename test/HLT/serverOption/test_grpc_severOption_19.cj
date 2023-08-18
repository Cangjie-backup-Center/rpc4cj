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
public class GRPCServerTest {
    //https://gitee.com/HW-PLLab/grpc/issues/I5WZ6G
    @Skip
    @TestCase
    func testbb():Unit{
        var port: UInt16 = 0
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
		ss.bind()
        var cla01=Cla_Instance()
        let unaryInterceptor01=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor02=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor03=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor04=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor05=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor06=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor07=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let opts=Array<ServerOption>([unaryInterceptor01,unaryInterceptor02,unaryInterceptor03,unaryInterceptor04,unaryInterceptor05,unaryInterceptor06,unaryInterceptor07])
		port = portTrans(ss.localAddress.port)
 		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server.newServer(opts)
            registerGreeterServer(server, ServerTest())
            let _ :GrpcError = server.serve(lis)
		}
		sleep(Duration.second)
        var req = HelloRequest()
        req.name = "World"
        var resp = HelloReply()
        var con:ClientConn = dial("127.0.0.1:${port}")
        con.invoke("/helloworld.Greeter/SayHello", req, resp)
        @Assert(resp.toString(), "{message: \"${respStr}\"}")
    }
}
