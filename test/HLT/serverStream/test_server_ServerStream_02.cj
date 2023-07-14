//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj     ../utils_test/build_data_common.cj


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