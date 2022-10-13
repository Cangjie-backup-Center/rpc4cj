// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*
from compress import zlib.*
from std import io.*


main (){
    let inbuf: ArrayList<Byte> = ArrayList<Byte>()
    let (arr, err): (ArrayList<Byte>, GrpcError) = compress(inbuf)

    if (!err.isNull()) {
        println(-1)
        return -1
    }

    let compData: ArrayList<Byte> = ArrayList<Byte>([1, 2, 3, 4, 5, 6, 7, 8, 9, 0])
    let (data, data2): (ArrayList<Byte>, ArrayList<Byte>) = msgHeader(ArrayList<Byte>(), compData)


    var bf: Array<Byte> = Array<Byte>(1024 * 4, {i => UInt8(i % 256)})
    let (res, err2): (ArrayList<Byte>, GrpcError) = compress(ArrayList<Byte>(bf))
    println(res.size)
    if (res.size == 0) {
        println(-2)
        return -2
    }

    let (res3, num, err3): (Array<Byte>, Int64, GrpcError) = decompress(Array<UInt8>(res), 1024 * 5)
    /*
    if (res3.size == 0) {
        println(-3)
        return -3
    }*/

    let err4: GrpcError = toRPCErr(ErrUnexpectedEOF())
    println("err4.getError() = ${err4.getError()}")
    if (err4.isNull()) {
        println(-4)
        return -4
    }

    
    return 0
}
