//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/parsestringdata.cj  ../utils_test/build_data_common.cj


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
	public open func setTrailer(md: HashMap<String, Array<String>>): GrpcError

*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "测试server端-..哈哈哈哈，测试通了！"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}


@Test
public class GRPCServerTest {
    var port: UInt16 = 0
	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	var sss = ss.bind()
	let parseDataStr:ParseDataStr = ParseDataStr()
	let cla_Instance:Cla_Instance = Cla_Instance()
	let stream_Instance:Stream = cla_Instance.getInstanceCla_Stream()


    @TestCase   
    func testGRPC():Unit{
		port = portTrans(ss.localAddress.port)
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = cla_Instance.getInstanceCla_Server()[0] //定制server
			registerGreeterServer(serverIns, ServerTest())
			var md_1: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
			// public open func setTrailer(md: HashMap<String, Array<String>>): GrpcError
			var trailerRes = stream_Instance.setTrailer(md_1)  
			@Assert(trailerRes is GrpcError,true)
			var headerMum_1:UInt32 = trailerRes.code
			@Assert(headerMum_1,0)
			
			/* ####################################### */
			var arrStr :Array<String> = Array<String>(["Trailer","grpc_test"])
			var md_2: HashMap<String, Array<String>> = HashMap<String, Array<String>>([("setTrailer",arrStr)])//非空
			var trailerRes_2 = stream_Instance.setTrailer(md_2)  
			@Assert(trailerRes_2 is GrpcError,true)
			var headerMum_2:UInt32 = trailerRes_2.code
			println("headerMum_2 :: > ${headerMum_2}")
			var trailerRes_3:HashMap<String, Array<String>>  =stream_Instance.getTrailer() //获取经设置的尾部信息
			@Assert(trailerRes_3.size,1)  // [(setTrailer, [Trailer, grpc_test])]
			
			var _ :GrpcError = serverIns.serve(lis)  //暂未提供干预server中断的接口，当前无法依其返回值做观测
		}

		sleep(Duration.second)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var state:ConState = con.getState()
		@Assert(state.toString(),"IDLE")

		con.invoke("/helloworld.Greeter/SayHello", req, resp) //通过网络发送 RPC 请求并在收到响应后返回
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)

    }
}
