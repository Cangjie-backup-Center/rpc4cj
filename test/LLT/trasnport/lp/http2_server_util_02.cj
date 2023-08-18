// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*
from net import tls.*
from std import time.*

var port: UInt16 = 0
main (){
    try {
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
        ss.bind()
        port = ss.localAddress.port

        println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let lis2: GRPCServerSocket = lis

        if(!(lis == lis2)) {
            println(-1)
            return -1
        }

        if(lis != lis2) {
            println(-1)
            return -1
        }

        let timeout: Duration = Duration.second*(1)
        lis.setDeadline(timeout)

        lis.accept()

        lis.isClosed()
        lis.close()
    } catch (e: Exception) {
        return 0
    }

    return 0
}