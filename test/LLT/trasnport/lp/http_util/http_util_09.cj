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


main (){

    try {
        var addr: SocketAddress = InputStreamConn(ByteArrayStream()).getLocalAddr()
        if (addr.toString().isEmpty()) {
            println(-1)
            return -1
        }
        addr = InputStreamConn(ByteArrayStream()).getRemoteAddr()
        if (addr.toString().isEmpty()) {
            println(-2)
            return -2
        }
    } catch (e: Exception) {
        return 0
    }

    return -1
}