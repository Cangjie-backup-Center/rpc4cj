//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base02.cj     ../utils_test/build_data_common.cj

from std import io.*
from std import socket.*
from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from rpc4cj import http2.frame.*
from rpc4cj import http2.hpack.*
from rpc4cj import http2.buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

var respStr="测试server端-..哈哈哈哈，测试通了！"
class SubGreeterServer <: GreeterServer {
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr
		return (hy, GrpcError())
	}
	public func SayHello02(_: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr+"SayHello02"
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ServerTest {
    var port: UInt16 = 0
	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	var sss = ss.bind()
    var servicesInfo=HashMap<String, ServiceInfo>()
    //注册多个服务,处理正常，获取服务信息正常
    @TestCase
    func testGetServiceInfo02():Unit{
        port = portTrans(ss.localAddress.port)
		let _=Array<ServerOption>()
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
			var _ : GrpcError = serverIns.serve(lis)
		}
        @Assert(servicesInfo.size,2)
        @Assert(servicesInfo.contains("helloworld.Greeter"),true)
        @Assert(servicesInfo.contains("helloworld.Greeter02"),true)
    }
}