// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*
from std import socket.*
from grpc import http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let fr: Framer = Framer(conn, 1024)

    fr.allowIllegalReads = true

    let ERROR_FRAME: Frame = Frame(0, 1, 0, 0)
    var err: GrpcError = fr.checkFrameOrder(ERROR_FRAME)

    if (!err.isNull()) {
        println(-1)
        return -1
    }

    fr.allowIllegalReads = false
    err = fr.checkFrameOrder(ERROR_FRAME)
    if (!err.isNull()) {
        println(-2)
        return -2
    }

    return 0
}