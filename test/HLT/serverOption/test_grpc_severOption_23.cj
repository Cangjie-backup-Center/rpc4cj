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
    @TestCase
    func testallServerOption():Unit{
        var port: UInt16 = 0
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
		ss.bind()
        let cla01=Cla_Instance()
        let maxHeaderListSize=maxHeaderListSize(UInt32(8))
        let maxRecvMsgSize=maxRecvMsgSize(Int64(8))
        let maxSendMsgSize=maxSendMsgSize(Int64(80))
        let numStreamWorkers=numStreamWorkers(UInt32(8))
        let readBufferSize=readBufferSize(Int64(8))
        let statsHandler=statsHandler(SubGrpcHandler())
        let streamInterceptor=streamInterceptor(cla01.getInstance_StreamServerInterceptor())
        // let unaryInterceptor0=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unknownServiceHandler=unknownServiceHandler(cla01.getInstanceCla_StreamHandler())
        let writeBufferSize=writeBufferSize(Int64(8))
        let maxMsgSize=maxMsgSize(Int64(8))
        let opts=Array<ServerOption>([maxHeaderListSize,maxRecvMsgSize,maxSendMsgSize,numStreamWorkers,readBufferSize,statsHandler,streamInterceptor,unknownServiceHandler,writeBufferSize,maxMsgSize])
		port = portTrans(ss.localAddress.port)
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let server: Server = Server.newServer(opts)
			registerGreeterServer(server, ServerTest())
			var _ :GrpcError = server.serve(lis)
		}
		sleep(Duration.second)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")
		con.invoke("/helloworld.Greeter/SayHello", req, resp)
		@Assert(resp.toString(),  "{message: \"${respStr}\"}")
    }
}
