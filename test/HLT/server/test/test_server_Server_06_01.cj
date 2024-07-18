//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../../utils_test/server_test_base.cj     ../../utils_test/build_data_common.cj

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

var respStr="测试server端-..哈哈哈哈，测试通了！"
class SubGreeterServer <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ServerTest {
    //server调用stop之后调用dail
    @TestCase
    func testStop01():Unit{
        var port: UInt16 = 0
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
		ss.bind()
		port = portTrans(ss.localAddress.port)
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let serverIns: Server = Server()
        registerGreeterServer(serverIns, SubGreeterServer())
		spawn{ =>
			var _ :GrpcError = serverIns.serve(lis)
		}
        sleep(Duration.second)
        var con:ClientConn = dial("127.0.0.1:${port}")
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
        serverIns.stop()
        sleep(Duration.second)
        var flag=1
        try{
            con.invoke("/helloworld.Greeter/SayHello", req, resp)
            sleep(Duration.second)
        }catch(e:Exception){
            println("Exception: ${e}")
            if(e.toString().contains("SocketException")){
                flag=0
            }
        } 
        @Assert(flag,0)
    }
}