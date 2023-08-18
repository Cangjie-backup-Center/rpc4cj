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


class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "Hello" 
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}


@Test
public class GRPCServerTest {
    var port: UInt16 = 5052
	let ss: TcpServerSocket = TcpServerSocket(bindAt: portTrans(port))
	var sss = ss.bind()
	let cla_Instance:Cla_Instance = Cla_Instance()
	var serverIns: Server = Server()
	let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
	var req = HelloRequest()
	var resp = HelloReply()
	var con = dial("127.0.0.1:${port}")

	public override func beforeAll(): Unit {
		ss.bind()		
		spawn{ =>
			// serverIns = cla_Instance.getInstanceCla_Server()[0] 
			registerGreeterServer(serverIns, ServerTest())
			serverIns.serve(lis)
		}
		sleep(Duration.second)
		req.name = "world"
    }

    public override func afterEach(): Unit {
		
	}

	@Bench[10]
    @TestCase   
    func testGRPCInvoke10():Unit{
		con.invoke("/helloworld.Greeter/SayHello", req, resp) 
    }

	@Bench[100]
    @TestCase   
    func testGRPCInvoke100():Unit{
		con.invoke("/helloworld.Greeter/SayHello", req, resp) 
    }

	@Bench[300]
    @TestCase   
    func testGRPCInvoke300():Unit{
		con.invoke("/helloworld.Greeter/SayHello", req, resp) 
    }

	@Bench[1000]
    @TestCase   
    func testGRPCInvoke1000():Unit{
		con.invoke("/helloworld.Greeter/SayHello", req, resp) 
    }


}
