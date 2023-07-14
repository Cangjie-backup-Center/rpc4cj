// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*

from std import socket.*
from std import io.*
from rpc4cj import http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let fr: Framer = Framer(conn, 1024)
    let fr2: Framer = Framer(conn, -1024, reader: ByteArrayStream())
    try {
        fr.writePing(false, Array<UInt8>([2, 4, 16, 16, 9, 14, 7, 7]))
        return 0
    } catch (e: Exception) {
        return 0
        println("并未实际发送")
    }

    return 0
}