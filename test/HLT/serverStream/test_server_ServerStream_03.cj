//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj     ../utils_test/build_data_common.cj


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

var respStr="测试server端-..哈哈哈哈，测试通了！"
class SubGreeterServer <: GreeterServer {
	public func SayHello(_: HelloRequest): (HelloReply, GrpcError) {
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
    func testSetTrailer01():Unit{
       var md= HashMap<String, Array<String>>([("header01",Array<String>(["content-type","form-data"]))])
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.setTrailer(md)
    }
    @TestCase
    func testSetTrailer02():Unit{
       var md= HashMap<String, Array<String>>([("header01",Array<String>(["content-type","form-data"]))])
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.setTrailer(md)
       serverStream01.setTrailer(md)
    }
    @TestCase
    func testSetTrailer03():Unit{
       var md= HashMap<String, Array<String>>()
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.setTrailer(md)
    }
    @TestCase
    func testSetTrailer04():Unit{
       var md= HashMap<String, Array<String>>([(".",Array<String>(["content-type","form-data"])),(":",Array<String>(["content-type","form-data"]))])
       serverStream01=cla_Instance.getInstanceCla_ServerStream()[0]
       serverStream01.setTrailer(md)
    }
}