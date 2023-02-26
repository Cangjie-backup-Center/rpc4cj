//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../../utils_test/server_test_base.cj     ../../utils_test/build_data_common.cj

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

var respStr="测试server端-..哈哈哈哈，测试通了！"
class SubGreeterServer <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ServerTest {
    //server调用stop之后调用dail
    @TestCase
    func testStop01():Unit{
        var port: UInt16 = 0
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
        port=ss.port
		let opts=Array<ServerOption>()
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let serverIns: Server = Server()
        registerGreeterServer(serverIns, SubGreeterServer())
		spawn{ =>
			var aa :GrpcError = serverIns.serve(lis)
		}
        sleep(1 * 1000 * 1000 * 1000)
        var con:ClientConn = dial("127.0.0.1:${port}")
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
        serverIns.stop()
        sleep(1 * 1000 * 1000 * 1000)
        var flag=1
        try{
            con.invoke("/helloworld.Greeter/SayHello", req, resp)
            sleep(1 * 1000 * 1000 * 1000)
        }catch(e:Exception){
            println("Exception: ${e}")
            if(e.toString().contains("SocketException")){
                flag=0
            }
        } 
        @Assert(flag,0)
    }
}