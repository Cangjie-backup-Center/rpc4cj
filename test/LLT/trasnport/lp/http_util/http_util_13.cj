// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*
from net import tls.*
from std import time.*


main (){
    try {
        var cfg = TlsClientConfig("")
        TlsConn(TlsSocket(TCP, "127.0.0.1", 0, cfg)).getRemoteAddr()
    } catch (e: Exception) {
        return 0
        println("err")
    }

    return 0
}