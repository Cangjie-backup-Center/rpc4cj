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
public import std.sync.*
public import std.time.*

var port: UInt16 = 0
main (){
    try {
        println(0)
        //let utf8Data: Array<UInt8> = Array<UInt8>([96, 97])
        //let str1: String = String.fromUtf8(utf8Data)
        let str1: String = "http_util.cj"
        let cfg: TlsServerConfig = TlsServerConfig(X509Certificate.decodeFromPem(str1), PrivateKey.decodeFromPem(str1))
        println(1)
        let socket: TcpServerSocket = TcpServerSocket(bindAt: port)
        socket.bind()
        let ss: TlsSocket = TlsSocket.server(socket.accept(),serverConfig: cfg)
        port = ss.localAddress.port
        println(2)

        spawn{ =>
            GRPCServer.GrpcTlsS(ss).accept()
        }
        sleep(Duration.second)
    } catch (e: Exception) {
        e.printStackTrace()
        return 0
    }

    return -1
}