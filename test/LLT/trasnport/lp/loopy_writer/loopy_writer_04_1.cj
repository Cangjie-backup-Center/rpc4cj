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
    let writer: BufWriter = BufWriter(4096, conn, directReadWrite: false)
    writer.directReadWrite = false
    //let framer: Framer = Framer(conn, 1024)
    let framer: Framer = Framer(ByteArrayStream(), writer)

    let lw: LoopyWriter = LoopyWriter(side: 2, framer: framer)

    let any: CbItem = EarlyAbortStream(httpStatus: 404,
                                       streamID: 3,
                                       contentSubtype: "",
                                       status: NULL_ERR,
                                       rst: true)
    var err: GrpcError = lw.handle(any)
    println("err.getError() = ${err.getError()}")
    if (!err.isNull()) {
        println(-1)
        return -1
    }


    return 0
}