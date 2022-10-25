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
    let st: ServerHandlerTransport = ServerHandlerTransport()
    let (data, err): (Array<UInt8>, GrpcError) = st.handleMarshal(GrpcError(2, "ceshiyong!"))
    println("data = ${data}")
    println("err.getError() = ${err.getError()}")
    if (st.isNull()) {
        println(-1)
        return -1
    }

    let err2: GrpcError = st.write(Stream(), Array<UInt8>([96, 97, 98]), Array<UInt8>([96, 97, 98, 99]))
    if (!err2.isNull()) {
        println(-2)
        return -2
    }

    return 0
}