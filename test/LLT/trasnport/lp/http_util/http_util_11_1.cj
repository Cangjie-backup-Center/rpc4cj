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
        SocketConn(Socket(TCP, "127.0.0.1", port)).close()
    } catch (e: Exception) {
        return 0
    }

    return 0
}