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
public class GRPCServerTest {
    var port: UInt16 = 0
	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	var aaa = ss.bind()
	let cla01=Cla_Instance()
    let unaryInterceptor01=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
    let opts=Array<ServerOption>([unaryInterceptor01])
    
    @TestCase
    func test_grpc_severOption_19_01_01():Unit{
		port = portTrans(ss.localAddress.port)
 		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
            let server: Server = Server.newServer(opts)
            registerGreeterServer(server, ServerTest())
            let _ :GrpcError = server.serve(lis)
		}
		sleep(Duration.second)
        var req = HelloRequest()
        req.name = "World"
        var resp = HelloReply()
        var con:ClientConn = dial("127.0.0.1:${port}")
        con.invoke("/helloworld.Greeter/SayHello", req, resp)

        @Assert(resp.toString(), "{}")
    }
}
