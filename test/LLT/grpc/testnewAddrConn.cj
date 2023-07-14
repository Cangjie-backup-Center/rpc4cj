// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from std import sync.*
from std import time.*

main (){
    let ss: SocketServer = SocketServer(TCP, "127.0.0.1", 50055)
    let ss2: SocketServer = SocketServer(TCP, "127.0.0.1", 50056)
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
        let lis2: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss2))
        let server2: Server = Server()
        server2.serve(lis2)
	}

    sleep(Duration.second)

    var con = dial("127.0.0.1:50055")
    con.newAddrConn("127.0.0.1:50056")
    con.WaitForStateChange(ConState.IDLE)
    if (con.getState() != ConState.SHUTDOWN) {
        println(true)
        return 0
    }
    return 1
}