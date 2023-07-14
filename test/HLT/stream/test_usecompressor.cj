//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/build_data_common.cj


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

/*
	public func useCompressor(): Unit
*/

var str1:String = "Hello "
class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = str1 + hr.name
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class GRPCTest {
    var port: UInt16 = 50051

    @TestCase   
    func testUseCompressor01():Unit{
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port = ss.port

        spawn{ =>
            println("ss=${ss.address}")//127.0.0.1:50051/hello
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }

        sleep(Duration.second)

        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "reqBody"
        var con:ClientConn = dial("127.0.0.1:${port}")
        con.useCompressor() // 启用默认 zlib 内置压缩器压缩请求数据
        con.invoke("/helloworld.Greeter/SayHello",req,resp)
        println("resp:>> ${resp}")
        @Assert((resp.toString().contains("Hello reqBody")),true)

    }

    @TestCase   
    func testUseCompressor02():Unit{
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port + 1)
        port = ss.port

        spawn{ =>
            println("ss=${ss.address}")//127.0.0.1:50051/hello
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }

        sleep(Duration.second)

        var req = HelloRequest()
        var resp = HelloReply()
         var reqBody:String = "勇敢牛牛>>【不怕困难】********%……￥######{come@!!!!!!!} " + """
            just do it 
            ！
        """
        req.name = reqBody
        var con:ClientConn = dial("127.0.0.1:${port}")
        con.useCompressor() // 启用默认 zlib 内置压缩器压缩请求数据
        con.invoke("/helloworld.Greeter/SayHello",req,resp)
        println("resp:>> ${resp}")
        @Assert((resp.toString().contains("勇敢牛牛")),true)
    }

}

