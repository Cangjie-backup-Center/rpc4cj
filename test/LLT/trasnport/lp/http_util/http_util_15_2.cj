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

        let gs = GRPCServer.GrpcTlsS(ss)
        let str: String = gs.toString()
        if (str.isEmpty()) {
            println(-1)
            return -1
        }

        let timeout: Duration = Duration.second*(1)
        gs.accept(timeout)
    } catch (e: Exception) {
        return 0
    }

    return -1
}