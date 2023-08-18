// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*
from net import tls.*
from net import http.*
from std import time.*

var port: UInt16 = 0
main (){

    let w: ResponseWriteStream = EmptyResponseWriteStream()
    var r: HttpRequest = HttpRequestBuilder
        .new()
        .method("GET")
        .url("http://127.0.0.1:50055/")
        .version(HTTP2_0)
        .build()
    let stats: Array<GrpcHandler> = Array<GrpcHandler>()
    var res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (res[1].isNull()) {
        println(1)
        return 1
    }

    var bas: ByteArrayStream = ByteArrayStream()
    let str: String = "测试--serveHTTP--通啦"
    bas.write(str.toUtf8Array())
    var header: HttpHeaders = HttpHeaders()
    header.add("Content-Type", "abc")//"application/grpc"
    header.add("Content-Type", "application/grpc")//"application/grpc"
    header.add("grpc-timeout", "230207")//"application/grpc"
    r = HttpRequestBuilder
        .new()
        .setHeaders(header)
        .method("POST")
        .url("http://127.0.0.1:50055/")
        .version(HTTP2_0)
        .body(str.toUtf8Array())
        .build()
    res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (res[1].isNull()) {
        println(2)
        return 2
    }


    res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (res[1].isNull()) {
        println(2)
        return 2
    }




    return 0
}