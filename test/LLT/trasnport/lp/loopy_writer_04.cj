// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let framer: Framer = Framer(conn, 1024)
    let lw: LoopyWriter = LoopyWriter(framer: framer)

    let any: CbItem = EarlyAbortStream()
    var err: GrpcError = lw.handle(any)
    if (err.isNull()) {
        println(-1)
        return -1
    }

    try {
        let lw2: LoopyWriter = LoopyWriter(side: 2, framer: framer)
        let any2: CbItem = EarlyAbortStream()
        var err2: GrpcError = lw2.handle(any2)
    } catch (e: Exception) {
        println("err")
    }


    return 0
}