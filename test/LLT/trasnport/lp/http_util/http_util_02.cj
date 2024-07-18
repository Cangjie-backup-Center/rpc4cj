// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.time.*


main (){
    let (_, err): (Duration, GrpcError) = decodeTimeout("a")
    if(err.isNull()) {
        println(-1)
        return -1
    }

    let (_, err2): (Duration, GrpcError) = decodeTimeout("123456789abc")
    if(err2.isNull()) {
        println(-2)
        return -2
    }

    let (_, err3): (Duration, GrpcError) = decodeTimeout("12x")
    if(err3.isNull()) {
        println(-3)
        return -3
    }

    let (_, err4): (Duration, GrpcError) = decodeTimeout("12S")
    if(!err4.isNull()) {
        println(-4)
        return -4
    }

    return 0
}