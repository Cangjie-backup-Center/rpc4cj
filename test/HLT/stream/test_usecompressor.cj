//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/build_data_common.cj


public import std.io.*
public import std.socket.*
public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.http2.frame.*
public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.buffer.*
public import std.sync.*
public import std.time.*
public import protobuf.*
public import std.collection.*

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
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	    ss.bind()
        port = portTrans(ss.localAddress.port)

        spawn{ =>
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
        @Assert((resp.toString().contains("Hello reqBody")),true)

    }

    @TestCase   
    func testUseCompressor02():Unit{
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port + 1)
	    ss.bind()
        port = portTrans(ss.localAddress.port)

        spawn{ =>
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
        @Assert((resp.toString().contains("勇敢牛牛")),true)
    }

}

