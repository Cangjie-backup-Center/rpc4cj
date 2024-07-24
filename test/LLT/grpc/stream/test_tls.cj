// DEPENDENCE: ./example-cert.pem
// DEPENDENCE: ./example-key.pem
// DEPENDENCE: ./example-cert_e.pem
// DEPENDENCE: ./example-key_e.pem
// DEPENDENCE: ./server_test_base.cj
// EXEC: cjc %import-path %L %l %f ./server_test_base.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import std.io.*
public import std.collection.*
public import net. tls.*
public import crypto.x509.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import protobuf.*
public import std.sync.*
public import std.time.*
public import std.fs.*

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

let strServer: String = "test"
var port: UInt16 = 0
let num: Int64 = 5

main() {
    let pem = String.fromUtf8(File("./example-cert.pem", OpenOption.Open(true, false)).readToEnd())
    let key = String.fromUtf8(File("./example-key.pem", OpenOption.Open(true, false)).readToEnd())
    var cfg_temp = TlsServerConfig(X509Certificate.decodeFromPem(pem),PrivateKey.decodeFromPem(key))
    cfg_temp.supportedAlpnProtocols = ["h2"]
    let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
    ss.bind()
    let cfgs = cfg_temp
    port = portTrans(ss.localAddress.port)
    
    spawn{ =>
        let serve = TlsSocket.server(ss.accept(),serverConfig: cfgs)
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcTlsS(serve))
        let server: Server = Server()
        registerGreeterServer(server, ServerTest())
        server.serve(lis)
    }

    sleep(Duration.second)

    var req = HelloRequest()
    req.name = "World"
    var cfg = TlsClientConfig()
    cfg.verifyMode = CustomCA(X509Certificate.decodeFromPem(pem))
    cfg.alpnProtocolsList = ["h2"]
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
    
    for (_ in 0..num) {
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
