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
from std import math.*

/* 
	public func inTapHandle(handle: ServerInHandle): ServerOption
	public func withInitialWindowSize(s: Int32): DialOption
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
    var returnFlag: Int16 = -1
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	let parseDataStr:ParseDataStr = ParseDataStr()
	let cla_Instance:Cla_Instance = Cla_Instance()
	var f1={a:ServerOptions => return ()}
	var serverOptions:ServerOption = FuncServerOption(f1) // class FuncServerOption <: ServerOption
	var dialOption:DialOption  = SubDialOption()  // class SubDialOption <: DialOption


    @TestCase   
    func testGRPC():Unit{
		port = ss.port
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = Server()
			registerGreeterServer(serverIns, ServerTest())
			var aa :GrpcError = serverIns.serve(lis) 
			// public func inTapHandle(handle: ServerInHandle): ServerOption
			serverOptions = inTapHandle(cla_Instance.getInstanceCla_ServerInHandle())
			@Assert(serverOptions is ServerOption,true)


		}

		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接

		// public func withInitialWindowSize(s: Int32): DialOption
		// 目前提供的dial不接受DialOption定制，没法去做参数校验
		try{
			dialOption = withInitialWindowSize(Int32.Min) 
		}catch(e1:Exception){
			// e1.printStackTrace()
			@Assert(parseDataStr.assertContainsStr(e1.toString(),"Illegal Value"),true)
			returnFlag = 0
		}
		dialOption = withInitialWindowSize(Int32.Max) 
		@Assert(dialOption is DialOption,true)
		con.invoke("/helloworld.Greeter/SayHello", req, resp) 
		// println("result: ${resp}")
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)
		@Assert(returnFlag,0)

    }
}
