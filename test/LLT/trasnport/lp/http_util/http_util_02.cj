// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import time.*


main (){
    let (time, err): (Duration, GrpcError) = decodeTimeout("a")
    if(err.isNull()) {
        println(-1)
        return -1
    }

    let (time2, err2): (Duration, GrpcError) = decodeTimeout("123456789abc")
    if(err2.isNull()) {
        println(-2)
        return -2
    }

    let (time3, err3): (Duration, GrpcError) = decodeTimeout("12x")
    if(err3.isNull()) {
        println(-3)
        return -3
    }

    let (time4, err4): (Duration, GrpcError) = decodeTimeout("12S")
    if(!err4.isNull()) {
        println(-4)
        return -4
    }

    return 0
}