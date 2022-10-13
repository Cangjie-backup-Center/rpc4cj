// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from net import tls.*
from std import time.*

var port: UInt16 = 0
main (){
    try {
        let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", port)))
        conn.close()
        println(0)
    } catch (e: Exception) {
        return -1
    }

    return 0
}