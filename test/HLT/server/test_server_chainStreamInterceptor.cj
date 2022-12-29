//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/parsestringdata.cj  ../utils_test/build_data_common.cj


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
	public func chainStreamInterceptor(interceptors: Array<StreamServerInterceptor>): ServerOption
	public func failOnNonTempDialError(bol: Bool): DialOption 
*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "哼哼哈嘿，测试通了！"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}


@Test
public class GRPCServerTest {
	var port: UInt16 = 0
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	let parseDataStr:ParseDataStr = ParseDataStr()
	let cla_Instance:Cla_Instance = Cla_Instance()
	var f1={a:ServerOptions => return ()}
	var serverOptions:ServerOption = FuncServerOption(f1) // class FuncServerOption <: ServerOption
	var dialOption:DialOption  = SubDialOption()  // class SubDialOption <: DialOption

    @TestCase   
    func testbb():Unit{
		port = ss.port
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = Server()
			registerGreeterServer(serverIns, ServerTest())
			var aa :GrpcError = serverIns.serve(lis)  //暂未提供干预server中断的接口，当前无法依其返回值做观测
			//chainStreamInterceptor(interceptors: Array<StreamServerInterceptor>): ServerOption
			var arr_StreamServerInterceptor = Array<StreamServerInterceptor>([cla_Instance.getInstance_StreamServerInterceptor()])
			serverOptions = chainStreamInterceptor(arr_StreamServerInterceptor)
			@Assert(serverOptions is ServerOption,true)
			var serviceInfo:HashMap<String, ServiceInfo> = serverIns.getServiceInfo()


		}

		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var target:String = con.getTarget()
		println("target :: > ${target}")
		@Assert(parseDataStr.assertContainsStr(target,"127.0.0.1:"),true)
		var state:ConState = con.getState()
		println("state :: > ${state.toString()}")
		@Assert(state.toString(),"IDLE")

		// failOnNonTempDialError(bol: Bool): DialOption
		dialOption = failOnNonTempDialError(true)
		@Assert(dialOption is DialOption,true)
		con.invoke("/helloworld.Greeter/SayHello", req, resp) //通过网络发送 RPC 请求并在收到响应后返回
		println("result: ${resp}")
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)

    }
}
