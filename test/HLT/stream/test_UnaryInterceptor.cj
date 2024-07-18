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