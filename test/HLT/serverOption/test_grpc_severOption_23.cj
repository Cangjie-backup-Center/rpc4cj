//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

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

public let respStr="测试server端-..哈哈哈哈，测试通了！"
class ServerTest <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}


@Test
public class GRPCServerTest {
    @TestCase
    func testallServerOption():Unit{
        var port: UInt16 = 0
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        let cla01=Cla_Instance()
        let maxHeaderListSize=maxHeaderListSize(UInt32(8))
        let maxRecvMsgSize=maxRecvMsgSize(Int64(8))
        let maxSendMsgSize=maxSendMsgSize(Int64(80))
        let numStreamWorkers=numStreamWorkers(UInt32(8))
        let readBufferSize=readBufferSize(Int64(8))
        let statsHandler=statsHandler(SubGrpcHandler())
        let streamInterceptor=streamInterceptor(cla01.getInstance_StreamServerInterceptor())
        let unaryInterceptor0=unaryInterceptor(cla01.getInstance_UnaryServerInterceptor())
        let unknownServiceHandler=unknownServiceHandler(cla01.getInstanceCla_StreamHandler())
        let writeBufferSize=writeBufferSize(Int64(8))
        let maxMsgSize=maxMsgSize(Int64(8))
        let opts=Array<ServerOption>([maxHeaderListSize,maxRecvMsgSize,maxSendMsgSize,numStreamWorkers,readBufferSize,statsHandler,streamInterceptor,unknownServiceHandler,writeBufferSize,maxMsgSize])
		port = ss.port
		spawn{ =>
			let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
			let server: Server = Server.newServer(opts)
			registerGreeterServer(server, ServerTest())
			var aa :GrpcError = server.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")
		con.invoke("/helloworld.Greeter/SayHello", req, resp)
		@Assert(resp.toString(),  "{message: \"${respStr}\"}")
    }
}
