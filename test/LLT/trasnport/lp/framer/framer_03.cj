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
    try {
        let (arr, err): (Array<UInt8>, GrpcError) = fr.writeContinuation(0, true, Array<UInt8>())
        if(arr.size > 0) {
            println(-1)
            return -1
        }
        fr.writeContinuation(3, true, Array<UInt8>())
        return 0
    } catch (e: Exception) {
        return 0
        println("并未实际发送")
    }

    return 0
}