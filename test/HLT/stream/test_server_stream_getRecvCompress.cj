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
	public func getRecvCompress(): String

*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "测试server端-..哈哈哈哈，测试通了！"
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
	let stream_Instance:Stream = cla_Instance.getInstanceCla_Stream()


    @TestCase   
    func testGRPC():Unit{

		port = ss.port
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = cla_Instance.getInstanceCla_Server()[0]
			registerGreeterServer(serverIns, ServerTest())
			// public func getRecvCompress(): String
			var recvCompressRes:String = stream_Instance.getRecvCompress()  // recvCompress:"199"
			println("recvCompressRes::> ${recvCompressRes}")
			@Assert(recvCompressRes,"199")
			var aa :GrpcError = serverIns.serve(lis)  //暂未提供干预server中断的接口，当前无法依其返回值做观测
			var serviceInfo:HashMap<String, ServiceInfo> = serverIns.getServiceInfo()

		}

		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var state:ConState = con.getState()
		@Assert(state.toString(),"IDLE")

		con.invoke("/helloworld.Greeter/SayHello", req, resp) //通过网络发送 RPC 请求并在收到响应后返回
		println("result: ${resp}")
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)

    }
}
