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
	public func get(k: String): ArrayList<String>
	public func append(k: String, v: ArrayList<String>): Unit
	public init(m: HashMap<String,ArrayList<String>>) 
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
    var returnFlag: Int16 = -1
	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	let parseDataStr:ParseDataStr = ParseDataStr()
	let cla_Instance:Cla_Instance = Cla_Instance()
	// public init(m: HashMap<String,ArrayList<String>>) 
	// HashMap<String,ArrayList<String>>([("cla_MetaData",ArrayList<String>(["str_data","come on"]))])
	let cla_MetaData:MetaData = cla_Instance.getInstanceCla_MetaData() 


    @TestCase   
    func testGRPC():Unit{
		ss.bind()
		port = portTrans(ss.localAddress.port)
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = cla_Instance.getInstanceCla_Server()[0] //定制server
			registerGreeterServer(serverIns, ServerTest())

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

		var metaData:ArrayList<String> = ArrayList<String>()
		// cla_MetaData.set("add_key",ArrayList<String>(["磨人的小妖精——()"]))  //set的当前key在原集合中不存在
		// public func append(k: String, v: ArrayList<String>): Unit
		cla_MetaData.append("append_key",ArrayList<String>(["磨人的小妖精——()"]))  //set的当前key在原集合中不存在

		// public func get(k: String): ArrayList<String>
		metaData = cla_MetaData.get("append_key") //[grpc, test_kill_Me]
		// println("metaData: ${metaData}")
		@Assert(metaData[0],"磨人的小妖精——()")

		metaData = cla_MetaData.get("cla_MetaData") //[str_data, come on]
		@Assert(metaData[0],"str_data")
		var strData:String = ##"
								go ahead 仓颉,
								test !!
							"##
		// public func append(k: String, v: ArrayList<String>): Unit
		cla_MetaData.append("append_key",ArrayList<String>(["grpc",strData,"test_kill_Me"])) //原集合中要set的key值已存在
		metaData = cla_MetaData.get("append_key") 
		@Assert(metaData.size , 4)
		@Assert(metaData[0],"磨人的小妖精——()")


    }
}
