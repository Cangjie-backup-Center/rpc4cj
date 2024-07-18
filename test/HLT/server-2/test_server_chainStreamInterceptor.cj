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
	public func chainStreamInterceptor(interceptors: Array<StreamServerInterceptor>): ServerOption
	public func failOnNonTempDialError(bol: Bool): DialOption 
*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "哼哼哈嘿，测试通了！"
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
	var f1={_:ServerOptions => return ()}
	var serverOptions:ServerOption = FuncServerOption(f1) // class FuncServerOption <: ServerOption
	var dialOption:DialOption  = SubDialOption()  // class SubDialOption <: DialOption

    @TestCase   
    func testbb():Unit{
		port = portTrans(ss.localAddress.port)
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = Server()
			registerGreeterServer(serverIns, ServerTest())
			var _ :GrpcError = serverIns.serve(lis)  //暂未提供干预server中断的接口，当前无法依其返回值做观测
			//chainStreamInterceptor(interceptors: Array<StreamServerInterceptor>): ServerOption
			var arr_StreamServerInterceptor = Array<StreamServerInterceptor>([cla_Instance.getInstance_StreamServerInterceptor()])
			serverOptions = chainStreamInterceptor(arr_StreamServerInterceptor)
			@Assert(serverOptions is ServerOption,true)
			var _:HashMap<String, ServiceInfo> = serverIns.getServiceInfo()

		}

		sleep(Duration.second)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var target:String = con.getTarget()
		@Assert(parseDataStr.assertContainsStr(target,"127.0.0.1:"),true)
		var state:ConState = con.getState()
		@Assert(state.toString(),"IDLE")

		// failOnNonTempDialError(bol: Bool): DialOption
		dialOption = failOnNonTempDialError(true)
		@Assert(dialOption is DialOption,true)
		con.invoke("/helloworld.Greeter/SayHello", req, resp) //通过网络发送 RPC 请求并在收到响应后返回
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)

    }
}
