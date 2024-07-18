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

        let gs = GRPCServer.GrpcTlsS(ss)
        println(2)
        gs.isClosed()
        println(3)
        gs.getAddr()
        println(4)
        gs.close()
        println(5)
    } catch (e: Exception) {
        return 0
    }

    return -1
}