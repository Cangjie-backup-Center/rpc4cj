// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*
from net import tls.*
from crypto import x509.*
from std import time.*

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