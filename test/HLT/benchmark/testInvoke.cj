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
	let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
	let cla_Instance:Cla_Instance = Cla_Instance()
	var serverIns: Server = Server()
	let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
	var req = HelloRequest()
	var resp = HelloReply()
	var con:ClientConn = dial("127.0.0.1:${port}")

	public override func beforeAll(): Unit {
		port = ss.port
		spawn{ =>
			// serverIns = cla_Instance.getInstanceCla_Server()[0] 
			registerGreeterServer(serverIns, ServerTest())
			serverIns.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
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
