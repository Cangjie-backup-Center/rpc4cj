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
    var returnFlag: Int32= 0

    @TestCase   
    func testStreamClientInterceptor01():Unit{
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
        opts.append(withStreamInterceptor(unary()))
        var con = dial("127.0.0.1:${port}",opts)

        let stream = con.newStreamClient()
        stream.doStreamRequest("/helloworld.Greeter/SayHello")

        let fut: Future<HelloReply> = spawn { =>
            var res = HelloReply()
            while(stream.recv(res)) {
                println(res.message)
            }
            return res
        }

        for (i in 0..3) {
            req.name = "World${i}"
            stream.sendStreamMsg(req)
        }
        stream.closeSend()

        let res: Option<HelloReply> = fut.get(1000 * 1000 * 1000 * 1000 )
        match (res) {
            case Some(v) => resp = v
            case None => throw Exception("gprc request timeout")
        }
        @Assert((resp.toString().contains("Hello World")),true)

    }


    @TestCase   
    func testStreamClientInterceptor02():Unit{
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

        var opts = ArrayList<DialOption>()
        opts.append(withStreamInterceptor(unary()))
        var con = dial("127.0.0.1:${port}",opts)

        let stream = con.newStreamClient()
         try{
            stream.doStreamRequest("/helloworld.Greeter/SayHello")
            let fut: Future<HelloReply> = spawn { =>
                var res = HelloReply()
                while(stream.recv(res)) {
                    println(res.message)
                }
                return res
            }
            for (_ in 0..3) {
                req.name = reqBody
                stream.sendStreamMsg(req)
            }
            stream.closeSend()
            let res: Option<HelloReply> = fut.get(1000 * 1000 * 1000 * 1000 )
            match (res) {
                case Some(v) => resp = v
                case None => throw Exception("gprc request timeout")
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