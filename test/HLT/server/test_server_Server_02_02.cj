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

@Test
public class ServerTest {
    //不注册服务
    @TestCase   
    func testRegisterService01():Unit{
        var port: UInt16 = 0
        let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
		port = ss.port
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let serverIns: Server = Server()
		spawn{ =>
			serverIns.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
		var req = HelloRequest()
		req.name = "World"
		var resp = HelloReply()
		var con:ClientConn = dial("127.0.0.1:${port}")
		var flag=1
		try{
		    con.invoke("/helloworld.Greeter/SayHello", req, resp)
		}catch(e:Exception){
		    if(e.toString().contains("UNIMPLEMENTED ERROR")){
			    flag=0
		    }
		}
		@Assert(flag,0)
    }
}