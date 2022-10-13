// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*

main (){

    let str: String = "server-20220929......123456789123456789123456789"
    let (data, err): (ArrayList<Byte>, GrpcError) = compress(ArrayList<Byte>(str.toUtf8Array()))
    if (data.size <= 0) {
        println(-1)
        return -1
    }
    println("data = ${data}")

    let (res, num, err2): (Array<Byte>, Int64, GrpcError) = decompress(Array<UInt8>(data), 1024)
    if (res.size < 0) {
        println(-2)
        return -2
    }
    println("res = ${res}")

    return 0
}