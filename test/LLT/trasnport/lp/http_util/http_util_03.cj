// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.time.*
public import encoding.base64.*


main (){

    var arr = Array<UInt8>([77, 97, 110])
    var str = toBase64String(arr)

    let (_, err): (Array<UInt8>, GrpcError) = decodeBinHeader(str)
    if(!err.isNull()) {
        println(-1)
        return -1
    }

    let (_, err2): (Array<UInt8>, GrpcError) = decodeBinHeader("@_~`")
    if(err2.isNull()) {
        println(-2)
        return -2
    }

    return 0
}