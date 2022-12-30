//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj     ../utils_test/build_data_common.cj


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
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class ServerTest {
	let cla_Instance:Cla_Instance = Cla_Instance()
    var serverStream01:ServerStream=cla_Instance.getInstanceCla_ServerStream()[0]
    @TestCase
    func testSendHeader01():Unit{
       var md= HashMap<String, Array<String>>([("header01",Array<String>(["content-type","form-data"]))])
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.sendHeader(md)
    }
    @TestCase
    func testSendHeader02():Unit{
       var md= HashMap<String, Array<String>>([("header01",Array<String>(["content-type","form-data"]))])
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.sendHeader(md)
       serverStream01.sendHeader(md)
    }
    @TestCase
    func testSendHeader03():Unit{
       var md= HashMap<String, Array<String>>()
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.sendHeader(md)
    }
    @TestCase
    func testSendHeader04():Unit{
       var md= HashMap<String, Array<String>>([(":",Array<String>(["content-type","form-data"])),(":",Array<String>(["content-type","form-data"]))])
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.sendHeader(md)
    }
}