//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../../utils_test/server_test_base.cj   ../../utils_test/parsestringdata.cj  ../../utils_test/build_data_common.cj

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
public import net.http.*



/*
	public func serveHTTP(w: ResponseWriteStream, r: Request): Unit
*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "测试server端-..测试通了！"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

class ResponseWriteStreamIns <: ResponseWriteStream {
    var bas: ByteArrayStream = ByteArrayStream()
    var out: ByteArrayStream = ByteArrayStream()
    let str: String = "set header ====>>"
    var hd: HttpHeaders = HttpHeaders()
    public func header(): HttpHeaders {
         bas.write(str.toArray())
         //hd.writeTo(bas)
        return hd
    }

    public func write(buf: Array<UInt8>): Unit {
        out.write(buf)
    }

    public func flush(): Unit{
       var bos:BufferedOutputStream<ByteArrayStream> = BufferedOutputStream<ByteArrayStream>(out)
       bos.flush()
    }

    public func writeStatusCode(_: Int64): Unit {}
}

@Test
public class GRPCServerTest {
    var port: UInt16 = 0
    var returnFlag: Int16 = 0
	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
    var ss2 = ss.bind()
	let parseDataStr:ParseDataStr = ParseDataStr()
	let claIns_ResponseWriteStream:ResponseWriteStreamIns = ResponseWriteStreamIns()
	let cla_Instance:Cla_Instance = Cla_Instance()

    @TestCase 
    func testGRPC():Unit{
		port = portTrans(ss.localAddress.port)
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: grpcServer = cla_Instance.getInstanceCla_Server()[0] //定制server
			// let str: String = "测试--serveHTTP--通啦"
			// bas.write(str.toArray())
			//let request: Request = Request(RequestMethod.POST, "http://127.0.0.1:${port}", bas)  // bas 为空
			let request: HttpRequest = HttpRequestBuilder().version(HTTP2_0).url("http://127.0.0.1:${port}").method("POST").build()
			request.headers.add("Content-Type", "application/grpc")
			request.headers.add("Accept-Language", "zh-CN")  // 设置多个header键值对时默认只生效第一个Content-Type
			let rsp: ResponseWriteStream = claIns_ResponseWriteStream
			// public func serveHTTP(w: ResponseWriteStream, r: Request): Unit
			serverIns.serveHTTP(rsp, request)

			registerGreeterServer(serverIns, ServerTest())
			var _ :GrpcError = serverIns.serve(lis)  
			
		}

		sleep(Duration.second)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")// 与服务端创建连接
		var state:ConState = con.getState()
		@Assert(state.toString(),"IDLE")
		con.invoke("/helloworld.Greeter/SayHello", req, resp) //通过网络发送 RPC 请求并在收到响应后返回
		// println("resp:> ${resp}")
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)
    }
}
