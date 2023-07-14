// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import time.*
from encoding import base64.*


main (){

    var arr = Array<UInt8>([77, 97, 110])
    var str = toBase64String(arr)

    let (data, err): (Array<UInt8>, GrpcError) = decodeBinHeader(str)
    if(!err.isNull()) {
        println(-1)
        return -1
    }

    let (data2, err2): (Array<UInt8>, GrpcError) = decodeBinHeader("@_~`")
    if(err2.isNull()) {
        println(-2)
        return -2
    }

    return 0
}