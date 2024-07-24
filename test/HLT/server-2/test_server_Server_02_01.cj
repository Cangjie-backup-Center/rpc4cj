//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base02.cj     ../utils_test/build_data_common.cj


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

public import rpc4cj.grpc.Server as grpcServer

var respStr="测试server端-..哈哈哈哈，测试通了！"
class SubGreeterServer <: GreeterServer {
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func SayHello02(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr+"SayHello02"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ServerTest {
    //注册两个grpc服务
    @TestCase   
    func testRegisterService01():Unit{
        var port: UInt16 = 0
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	    ss.bind()
		port = portTrans(ss.localAddress.port)
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let serverIns: Server = Server()
        serverIns.registerService(Greeter_ServiceDesc, SubGreeterServer())
        serverIns.registerService(Greeter_ServiceDesc02, SubGreeterServer())
		spawn{ =>
			var _ : GrpcError = serverIns.serve(lis)
		}
		sleep(Duration.second)
		var req = HelloRequest()
		var req02 = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var resp02 = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")
		con.invoke("/helloworld.Greeter/SayHello", req, resp)
		@Assert(resp.toString(),"{message: \"${respStr}\"}")
		con.invoke("/helloworld.Greeter02/SayHello02", req02, resp02)
		@Assert(resp02.toString(),"{message: \"${respStr}SayHello02\"}")
    }
}