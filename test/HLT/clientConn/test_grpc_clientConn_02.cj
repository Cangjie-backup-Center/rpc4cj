//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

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
public class ClientConnTest {
    var port: UInt16 = 0
	let server: Server = Server()
    var req = HelloRequest()
    var resp = HelloReply()
    public override func beforeAll(): Unit {
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
		ss.bind()
		port = portTrans(ss.localAddress.port)
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        registerGreeterServer(server, ServerTest())
		spawn{ =>
			server.serve(lis)
		}
		sleep(Duration.second)
    }
    //close之后状态改变，获取客户端状态
    @TestCase
    func testClose01():Unit{
		var con:ClientConn = dial("127.0.0.1:${port}")
		con.close()
		@Assert((con.getState()==ConState.SHUTDOWN),true)
    }
    //close之前invoke,正常返回响应
    @TestCase
    func testClose02():Unit{
		var con:ClientConn = dial("127.0.0.1:${port}")
		req.name = "World"
		con.invoke("/helloworld.Greeter/SayHello", req, resp)
		con.close()
		@Assert(resp.toString(),"{message: \"${respStr}\"}")
    }
    //close之后invoke，抛异常
    @TestCase
    func testClose03():Unit{
		var con:ClientConn = dial("127.0.0.1:${port}")
		req.name = "World"
		con.close()
		sleep(Duration.second)
		var flag=1
		try{
		    con.invoke("/helloworld.Greeter/SayHello", req, resp)
		}catch(e:Exception){
		    if(e.toString().contains("connect is isClosed")){
		        flag=0
		    }
		}
		@Assert(flag,0)
    }
}
