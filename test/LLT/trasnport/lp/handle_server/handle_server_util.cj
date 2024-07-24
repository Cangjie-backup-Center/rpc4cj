// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*
public import net. tls.*
public import std.time.*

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