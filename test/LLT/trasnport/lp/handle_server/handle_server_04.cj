// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from net import tls.*
from net import http.*
from std import time.*

var port: UInt16 = 0
main (){

    let w: ResponseWriteStream = EmptyResponseWriteStream()
    let stats: Array<GrpcHandler> = Array<GrpcHandler>()

    var bas: ByteArrayStream = ByteArrayStream()
    let str: String = "测试--serveHTTP--通啦"
    bas.write(str.toUtf8Array())
    var r: Request = Request(RequestMethod.POST, "http://127.0.0.1:50055/", bas)
    r.protoMajor = 2

    var header: Header = Header()
    header.add("Content-Type", "application/grpc")//"application/grpc"
    header.add("grpc-timeout", "20230207M")//"application/grpc"
    header.add("ceshi-k-bin", "ceshi-v")//"-bin"
    header.add("ceshi-k-2-bin", "")//"-bin"

    r.header = header

    var res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (res[1].isNull()) {
        println(1)
        return 1
    }

    return 0
}