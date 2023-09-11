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
	public func doStreamRequest(method: String): Unit
    public func newStreamClient(): ClientStream
    public func sendStreamMsg(message: MessageLite): Unit
    public func closeAndRecv(): ReadStream
    public func recv(output: MessageLite): Bool
    public func withStreamInterceptor(unary: StreamClientInterceptor): DialOption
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
    func testUnaryInterceptor01():Unit{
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
        req.name = "World"

        var opts = ArrayList<DialOption>()
        opts.append(WithUnaryInterceptor(unary()))

        var con = dial("127.0.0.1:${port}",opts )//linux
        // var con = dial("127.0.0.1:${port}")
        con.invoke("/helloworld.Greeter/SayHello",req,resp)
        @Assert((resp.toString().contains("Hello World")),true)

    }


    @TestCase   
    func testUnaryInterceptor02():Unit{
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port + 1)
	    ss.bind()
        port = portTrans(ss.localAddress.port)
        spawn{ =>
            println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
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
        var opts = ArrayList<DialOption>()
        opts.append(WithUnaryInterceptor(unary()))
        var con = dial("127.0.0.1:${port}",opts )//linux
        try{
            con.invoke("/helloworld.Greeter/SayHello",req,resp)

        }catch(e:Exception){
            println("Exception:>> ${e.toString()}")
            @Assert((e.toString().contains("error request")),true)
        }

    }
} 


class unary <: UnaryInvoker {
    public func orderUnaryClientInterceptor(method: String, req: MessageLite, resp: MessageLite): Unit {
         if (method == "/helloworld.Greeter/SayHello") {
            println("invoke method : ${method} succeed!")
        } else {
            throw Exception("error method")
        }

        var rq = (req as HelloRequest).getOrThrow()
        if (rq.name == "World") {
            println("request : ${rq.name}")  
        } else {
            throw Exception("error request")
        }

        var rs = (resp as HelloReply).getOrThrow()
            println("response :  ${rs.message.toString()}")
        if (rs.message.toString().contains("Hello")) {
            println("response ok")
        }
        else {
            throw Exception("error response")
        }  

    }
}