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

public let respStr="测试server端-..哈哈哈哈，测试通了！"
class ServerTest <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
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
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        var cla01=Cla_Instance()
        let unaryInterceptor01=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor02=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor03=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor04=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor05=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor06=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unaryInterceptor07=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let opts=Array<ServerOption>([unaryInterceptor01,unaryInterceptor02,unaryInterceptor03,unaryInterceptor04,unaryInterceptor05,unaryInterceptor06,unaryInterceptor07])
		port = ss.port
 		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server.newServer(opts)
            registerGreeterServer(server, ServerTest())
            let aa :GrpcError = server.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
        var req = HelloRequest()
        req.name = "World"
        var resp = HelloReply()
        var con:ClientConn = dial("127.0.0.1:${port}")
        con.invoke("/helloworld.Greeter/SayHello", req, resp)
        @Assert(resp.toString(), "{message: \"${respStr}\"}")
    }
}
