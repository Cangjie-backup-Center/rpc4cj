// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*
public import compress.zlib.*
public import std.io.*

main (){
    let count: Int64 = 1024 * 1024
    let arr: Array<Byte> = Array<Byte>(count, {i => UInt8(i % 256)})
    println("arr.size = ${arr.size}")

    let (data, _): (Array<Byte>, GrpcError) = compressGRPC(arr)
    if (data.size <= 0) {
        println(-1)
        return -1
    }
    println("data.size = ${data.size}")

    let (res, _, _): (Array<Byte>, Int64, GrpcError) = decompress(data, count + 10)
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