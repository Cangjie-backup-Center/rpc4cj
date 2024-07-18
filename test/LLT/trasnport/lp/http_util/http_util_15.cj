// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*
public import net. tls.*
public import crypto.x509.*
public import std.time.*

var port: UInt16 = 0
main (){
    try {
        let cfg: TlsServerConfig = TlsServerConfig(X509Certificate.decodeFromPem(""), PrivateKey.decodeFromPem(""))
        println(0)
        let socket: TcpServerSocket = TcpServerSocket(bindAt: port)
        socket.bind()
        let ss: TlsSocket = TlsSocket.server(socket.accept(),serverConfig: cfg)
        port = ss.localAddress.port
        println(1)

        let timeout: Duration = Duration.second*(1)
        GrpcTlsS(ss).accept(timeout)
        println(2)
    } catch (e: Exception) {
        println("err")
        return 0
    }

    return -1
}