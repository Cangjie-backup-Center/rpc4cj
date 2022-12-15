// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from grpc import transport.*
from grpc import grpc.*

var port: UInt16 = 0
main (){
    let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
    port = ss.port
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
	}

    sleep(1 * 1000 * 1000 * 1000)

    var con = dial("127.0.0.1:${port}")
    try {
        con.close()   
    } catch (e: Exception) {
        println(false)
    }
    println(true)
    return 0
}