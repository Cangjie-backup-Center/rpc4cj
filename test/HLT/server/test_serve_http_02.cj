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
from net import http.ResponseWriteStream
from net import http.Header
from net import http.Request
from net import http.RequestMethod


/*
	public func serveHTTP(w: ResponseWriteStream, r: Request): Unit
*/

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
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
    var hd: Header = Header()
    public func header(): Header {
         bas.write(str.toUtf8Array())
         hd.writeTo(bas)
        return hd
    }

    public func write(buf: Array<UInt8>): Unit {
        out.write(buf)
    }

    public func flush(): Unit{
       var bos:BufferedOutputStream = BufferedOutputStream(out)
       bos.flush()
    }

    public func writeStatusCode(statusCode: Int64): Unit {}
}

@Test
public class GRPCServerTest {
    var port: UInt16 = 0
    var returnFlag: Int16 = 0
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	let parseDataStr:ParseDataStr = ParseDataStr()
	let claIns_ResponseWriteStream:ResponseWriteStreamIns = ResponseWriteStreamIns()
	let cla_Instance:Cla_Instance = Cla_Instance()

    @TestCase 
    func testGRPC():Unit{
		port = ss.port
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let serverIns: Server = cla_Instance.getInstanceCla_Server()[0] //定制server
			var bas: ByteArrayStream = ByteArrayStream()
			let str: String = "测试--serveHTTP--通啦"
			// bas.write(str.toUtf8Array())
			// init(method: RequestMethod, urlStr: String, body: InputStream)
			let request: Request = Request(RequestMethod.POST, "http://127.0.0.1:${port}", bas)  // bas 为空
			request.proto = "HTTP/2.0"
			request.protoMajor = 2
			request.protoMinor = 0
			request.header.add("Content-Type", "application/grpc")
			request.header.add("Accept-Language", "zh-CN")  // 设置多个header键值对时默认只生效第一个Content-Type
			let rsp: ResponseWriteStream = claIns_ResponseWriteStream
			// public func serveHTTP(w: ResponseWriteStream, r: Request): Unit
			serverIns.serveHTTP(rsp, request)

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
		// println("resp:> ${resp}")
		@Assert(parseDataStr.assertContainsStr(resp.toString(),"测试通了"),true)
    }
}
