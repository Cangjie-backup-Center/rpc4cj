// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import io.*
from std import socket.*
from rpc4cj import http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn)
    let fr: Framer = Framer(ByteArrayStream(), writer, lastHeaderStream: 6)

    var frame: Frame = Frame(0, 1, 0, 0)
    var err: GrpcError = fr.checkFrameOrder(frame)
    if (err.isNull()) {
        println(-1)
        return -1
    }

    frame = Frame(0, 9, 0, 3)
    err = fr.checkFrameOrder(frame)
    if (err.isNull()) {
        println(-2)
        return -2
    }

    return 0
}