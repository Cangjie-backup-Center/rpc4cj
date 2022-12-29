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
	public func get(k: String): ArrayList<String>
	public func delete(k: String)
	public init(m: HashMap<String,ArrayList<String>>) 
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
    var returnFlag: Int16 = 0
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	let parseDataStr:ParseDataStr = ParseDataStr()
	let cla_Instance:Cla_Instance = Cla_Instance()
	// public init(m: HashMap<String,ArrayList<String>>) 
	// HashMap<String,ArrayList<String>>([("cla_MetaData",ArrayList<String>(["str_data","come on"]))])
	let cla_MetaData:MetaData = cla_Instance.getInstanceCla_MetaData() 

    @TestCase 
    func testGRPC():Unit{
		port = ss.port
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = cla_Instance.getInstanceCla_Server()[0] //定制server
			registerGreeterServer(serverIns, ServerTest())
			var aa :GrpcError = serverIns.serve(lis)  
			
		}

		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var state:ConState = con.getState()
		@Assert(state.toString(),"IDLE")
		con.invoke("/helloworld.Greeter/SayHello", req, resp) //通过网络发送 RPC 请求并在收到响应后返回
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)
		var metaData:ArrayList<String> = ArrayList<String>()
		// public func delete(k: String)
		// HashMap<String,ArrayList<String>>([("cla_MetaData",ArrayList<String>(["str_data","come on"]))])
		try{
			cla_MetaData.delete("delete_key")  //当前key在原集合中不存在
		}catch(e1:Exception){
			// e1.printStackTrace()
			returnFlag = 0
		}

		metaData = cla_MetaData.get("cla_MetaData") //[str_data, come on]
		@Assert(metaData[0],"str_data")
		var strData:String = ##"
								go ahead 仓颉,
								test !!
							"##
		// public func append(k: String, v: ArrayList<String>): Unit
		cla_MetaData.append("append_key",ArrayList<String>(["grpc",strData,"test_kill_Me"])) //原集合中要set的key值已存在
		metaData = cla_MetaData.get("append_key") 
		// println("metaData: ${metaData}")
		@Assert(metaData.size , 3)
		@Assert(metaData[0],"grpc")

		try{
			cla_MetaData.delete("CLA_METADATA")  //当前key在原集合中存在(忽略大小写)  cla_MetaData
		}catch(e2:Exception){
			// e1.printStackTrace()
			returnFlag = -1
		}

		try{
			metaData = cla_MetaData.get("CLA_METADATA")   
		}catch(e3:Exception){
			// e2.printStackTrace()
			returnFlag = 0
		}

		@Assert(returnFlag,0)
    }
}
