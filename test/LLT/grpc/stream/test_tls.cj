// DEPENDENCE: ./example-cert.pem
// DEPENDENCE: ./example-key.pem
// DEPENDENCE: ./example-cert_e.pem
// DEPENDENCE: ./example-key_e.pem
// DEPENDENCE: ./server_test_base.cj
// EXEC: cjc %import-path %L %l %f ./server_test_base.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from std import io.*
from std import collection.*
from net import tls.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from protobuf import protobuf.*
from std import sync.*
from std import time.*

let strServer: String = "test"
var port: UInt16 = 0
let num: Int64 = 5

main() {
    var cfgs = TlsServerConfig("./example-cert.pem","./example-key.pem")
    cfgs.alpnList = ["h2"]
    let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfgs)
    port = ss.port

    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcTlsS(ss))
        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
    }

    sleep(Duration.second)

    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
     var cfg = TlsClientConfig("./example-cert.pem")
    cfg.alpnList = ["h2"]
    cfg.verifyMode = VerifyNone
    let con = dial("127.0.0.1:${port}", cfg: cfg)//linux
    let stream = con.newStreamClient()



    stream.doStreamRequest("/helloworld.Greeter/SayHello")

    let fut: Future<String> = spawn { =>
        var recv = HelloReply()
        while(stream.recv(recv)) {
            println(recv.message)
        }
        return "finish"
    }
    
    for (i in 0..num) {
        stream.sendStreamMsg(req)
    }

    stream.closeSend()

    let res: Option<String> = fut.get(1000 * 1000 * 1000 * 10 )
    match (res) {
        case Some(v) => println(v)
        case None => throw Exception("gprc request timeout")
    }
    return 0
}
