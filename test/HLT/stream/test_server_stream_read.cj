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
	public func read(data: Array<Byte>): Int64
	public func write(rMsg: RecvMsg): Unit

*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "终于测试通了！"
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
			let serverIns: Server = cla_Instance.getInstanceCla_Server()[0] //定制
			registerGreeterServer(serverIns, ServerTest())
			serverIns.serve(lis)  
			// public func read(data: Array<Byte>): Int64
			var baseData:Array<UInt8> = Array<UInt8>([12,8,14,23,99,100])
			var readRes:Int64 = stream_Instance.read(baseData)
			@Assert(readRes,0)
			/* ############################ */
			var byteArrayStream: ByteArrayStream = ByteArrayStream()
			byteArrayStream.write(Array<UInt8>([96, 97, 98, 99, 100]))
			let rMsg: RecvMsg = RecvMsg(buffer: byteArrayStream)
			// public func write(rMsg: RecvMsg): Unit
			stream_Instance.write(rMsg)
			var readRes_2:Int64 = stream_Instance.read(baseData)
			@Assert(readRes_2,5)

		}

		sleep(Duration.second)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var state:ConState = con.getState()
		@Assert(state.toString(),"IDLE")
		con.invoke("/helloworld.Greeter/SayHello", req, resp) 
		// println("result: ${resp}")
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"终于测试通了"),true)

    }
}
