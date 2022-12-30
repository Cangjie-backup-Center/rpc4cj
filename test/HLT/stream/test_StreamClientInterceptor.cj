//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/build_data_common.cj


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
    var returnFlag: Int32= 0

    @TestCase   
    func testStreamClientInterceptor01():Unit{
       let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port = ss.port
        spawn{ =>
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(1 * 1000 * 1000 * 1000)

        var req = HelloRequest()
        var resp = HelloReply()
        req.name = "World"
        var opts = ArrayList<DialOption>()
        opts.append(withStreamInterceptor(unary()))
        var con = dial("127.0.0.1:${port}",opts)

        var stream = con.newStreamClient()
        stream.doStreamRequest("/helloworld.Greeter/SayHello")
        for (i in 0..3) {
            req.name = "World${i}"
            stream.sendStreamMsg(req)
        }
        var readstream:ReadStream = stream.closeAndRecv()
        while (readstream.recv(resp)) {
            println("resp:>> ${resp}")
        }
        @Assert((resp.toString().contains("Hello World")),true)

    }


    @TestCase   
    func testStreamClientInterceptor02():Unit{
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port + 1)
        port = ss.port
        spawn{ =>
            println("ss=${ss.address}")//127.0.0.1:50051/hello
            let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server()
            registerGreeterServer(server, ServerTest())
            server.serve(lis)
        }
        sleep(1 * 1000 * 1000 * 1000)

        var req = HelloRequest()
        var resp = HelloReply()
        var reqBody:String = "勇敢牛牛>>【不怕困难】********%……￥######{come@!!!!!!!} " + """
            just do it 
            ！
        """

        var opts = ArrayList<DialOption>()
        opts.append(withStreamInterceptor(unary()))
        var con = dial("127.0.0.1:${port}",opts)

        var stream = con.newStreamClient()
         try{
            stream.doStreamRequest("/helloworld.Greeter/SayHello")
            for (i in 0..3) {
                req.name = reqBody
                stream.sendStreamMsg(req)
            }
            var readstream:ReadStream = stream.closeAndRecv()
            while (readstream.recv(resp)) {
                println("resp:>> ${resp}")
            }
          }catch(e:Exception){
            returnFlag = 1
        }
            @Assert((resp.toString().contains("just do it")),true)
            @Assert(returnFlag ,0)
        }

    }

class unary <: StreamClientInterceptor {
    public func orderStreamClientInterceptor(method: String): Unit {
        if (method == "/helloworld.Greeter/SayHello") {
            println("invoke method : ${method} succeed!")
        } else {
            throw Exception("error method")
        }
    }

    public func orderStreamClientInterceptorReq(req: MessageLite): Unit {
        var r = (req as HelloRequest).getOrThrow()
        if (r.name.size > 1) {
            println("request : ${r.name}")
        }
        else{
            throw Exception("request not needed")
        }  
    }

    public func orderStreamClientInterceptorResp(resp: MessageLite): Unit {
        var r = (resp as HelloReply).getOrThrow()
        if (r.message.toString().contains("Hello")) {
            println("response ok")
        }
        else {
            throw Exception("error response")
        }  
    }
}