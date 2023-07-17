// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*
from compress import zlib.*
from std import io.*

main (){
    let count: Int64 = 1024 * 1024
    let arr: Array<Byte> = Array<Byte>(count, {i => UInt8(i % 256)})
    println("arr.size = ${arr.size}")

    let (data, err): (Array<Byte>, GrpcError) = compressGRPC(arr)
    if (data.size <= 0) {
        println(-1)
        return -1
    }
    println("data.size = ${data.size}")

    let (res, num, err2): (Array<Byte>, Int64, GrpcError) = decompress(data, count + 10)
    if (res.size <= 0) {
        println(-2)
        return -2
    }
    println("res.size = ${res.size}")

    let flag: Bool = (res == arr)
    println("flag = ${flag}")

    if (!flag) {
        println(-3)
        return -3
    }

    return 0
}