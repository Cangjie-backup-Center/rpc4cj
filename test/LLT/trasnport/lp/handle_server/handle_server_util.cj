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

var port: UInt16 = 0
main (){
    var err: GrpcError = mapRecvMsgError(EOFError())
    if (err.isNull()) {
        println(-1)
        return -1
    }

    err = mapRecvMsgError(GrpcError(2, "ceshi"))
    if (err.isNull()) {
        println(-2)
        return -2
    }

    err = mapRecvMsgError(GrpcError(2, "body closed by handler"))
    if (err.isNull()) {
        println(-3)
        return -3
    }

    err = mapRecvMsgError(StreamError())
    if (err.isNull()) {
        println(-4)
        return -4
    }

    return 0
}