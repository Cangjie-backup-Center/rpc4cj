// EXEC: cjc %import-path %L %l %f %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.io.*

main (){

    let (arr, err): (Array<UInt8>, GrpcError) = recvAndDecompress(Parser(header: Array<UInt8>()), Stream(), 16, PayloadInfo())
    println("arr.size = ${arr.size}")
    println("err.getError() = ${err.getError()}")
    if (err.isNull()) {
        println(-1)
        return -1
    }

    let bas: ByteArrayStream = ByteArrayStream()
    bas.write(Array<Byte>([1, 0, 0, 0, 6, 31, 32, 33, 34, 35, 36]))
    let parser: Parser = Parser(r: bas)
    let (arr2, err2): (Array<UInt8>, GrpcError) = recvAndDecompress(parser, Stream(), 5, PayloadInfo())
    println("arr2.size = ${arr2.size}")
    println("err2.getError() = ${err2.getError()}")
    if (err2.isNull()) {
        println(-2)
        return -2
    }

    return 0
}