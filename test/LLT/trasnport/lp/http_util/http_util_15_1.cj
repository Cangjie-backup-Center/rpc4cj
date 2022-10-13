// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from net import tls.*

var port: UInt16 = 0
main (){
    try {
        println(0)
        let cfg: TlsServerConfig = TlsServerConfig("", "")
        println(1)
        let ss: TlsSocketServer = TlsSocketServer(TCP, "127.0.0.1", port, cfg)
        port = ss.port
        println(2)

        spawn{ =>
            GrpcTlsS(ss).accept()
        }
        sleep(1000 * 1000 * 1000)
    } catch (e: Exception) {
        return 0
        println("err")
    }

    return -1
}