// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*
from net import tls.*

var port: UInt16 = 0
main (){
    try {
        let cfg: TlsServerConfig = TlsServerConfig("", "")
        println(0)
        let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfg)
        port = ss.port
        println(1)

        let gs = GrpcTlsS(ss)
        println(2)
        gs.getAddr()
        println(3)
        gs.close()
        println(4)
    } catch (e: Exception) {
        return 0
        println("err")
    }

    return -1
}