// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from net import tls.*
from std import time.*

var port: UInt16 = 0
main (){
    try {
        let cfg: TlsServerConfig = TlsServerConfig("", "")
        println(0)
        let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfg)
        port = ss.port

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