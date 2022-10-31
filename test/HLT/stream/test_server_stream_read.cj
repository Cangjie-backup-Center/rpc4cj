//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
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
	public func read(data: Array<Byte>): Int64
	public func write(rMsg: RecvMsg): Unit

*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "终于测试通了！"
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
			let serverIns: Server = cla_Instance.getInstanceCla_Server()[0] //定制
			registerGreeterServer(serverIns, ServerTest())
			// public func read(data: Array<Byte>): Int64
			var baseData:Array<UInt8> = Array<UInt8>([12,8,14,23,99,100])
			var readRes:Int64 = stream_Instance.read(baseData)
			println("readRes :: > ${readRes}")
			@Assert(readRes,0)
			/* ############################ */
			var byteArrayStream: ByteArrayStream = ByteArrayStream()
			byteArrayStream.write(Array<UInt8>([96, 97, 98, 99, 100]))
			let rMsg: RecvMsg = RecvMsg(buffer: byteArrayStream)
			// public func write(rMsg: RecvMsg): Unit
			stream_Instance.write(rMsg)
			var readRes_2:Int64 = stream_Instance.read(baseData)
			println("readRes_2 :: > ${readRes_2}")
			@Assert(readRes_2,5)
			
			var aa :GrpcError = serverIns.serve(lis)  
			var serviceInfo:HashMap<String, ServiceInfo> = serverIns.getServiceInfo()


		}

		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var state:ConState = con.getState()
		// println("state :: > ${state.toString()}")
		@Assert(state.toString(),"IDLE")
		con.invoke("/helloworld.Greeter/SayHello", req, resp) 
		// println("result: ${resp}")
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"终于测试通了"),true)

    }
}
