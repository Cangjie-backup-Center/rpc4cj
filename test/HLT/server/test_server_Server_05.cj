//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base02.cj     ../utils_test/build_data_common.cj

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
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func SayHello02(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr+"SayHello02"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ServerTest {
    var port: UInt16 = 0
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
    var servicesInfo=HashMap<String, ServiceInfo>()
    //注册多个服务,处理正常，获取服务信息正常
    @TestCase
    func testGetServiceInfo02():Unit{
        port=ss.port
		let opts=Array<ServerOption>()
		let Greeter_ServiceDesc :ServiceDesc= ServiceDesc(
        	serviceName: "helloworld.Greeter",
        	handlerType: -1,
        	methods: [MethodDesc(methodName: "SayHello", handler:  Greeter_SayHello_Handler)],
        	metadata: "./helloworld.proto"
        )
		let Greeter_ServiceDesc02 :ServiceDesc= ServiceDesc(
        	serviceName: "helloworld.Greeter02",
        	handlerType: -1,
        	methods: [MethodDesc(methodName: "SayHello02", handler:  Greeter_SayHello02_Handler)],
        	metadata: "./helloworld.proto"
        )
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let serverIns: Server = Server()
        serverIns.registerService(Greeter_ServiceDesc, SubGreeterServer())
        serverIns.registerService(Greeter_ServiceDesc02, SubGreeterServer())
        servicesInfo=serverIns.getServiceInfo()
		spawn{ =>
			var aa :GrpcError = serverIns.serve(lis)
		}
        @Assert(servicesInfo.size,2)
        @Assert(servicesInfo.contains("helloworld.Greeter"),true)
        @Assert(servicesInfo.contains("helloworld.Greeter02"),true)
    }
}