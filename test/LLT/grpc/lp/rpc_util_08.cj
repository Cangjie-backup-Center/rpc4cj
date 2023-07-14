// EXEC: cjc %import-path %L %l %f %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import io.*

main (){

    let bas: ByteArrayStream = ByteArrayStream()
    bas.write(Array<Byte>([3, 0, 0, 0, 6, 31, 32, 33, 34, 35, 36]))
    let parser: Parser = Parser(r: bas)
    let (arr, err): (Array<UInt8>, GrpcError) = recvAndDecompress(parser, Stream(), 10, PayloadInfo())
    if (err.isNull()) {
        println(-1)
        return -1
    }

    let bas2: ByteArrayStream = ByteArrayStream()
    bas2.write(Array<Byte>([1, 0, 0, 0, 6, 31, 32, 33, 34, 35, 36]))
    let parser2: Parser = Parser(r: bas2)
    let (arr2, err2): (Array<UInt8>, GrpcError) = recvAndDecompress(parser2, Stream(), 10, PayloadInfo())
    println("arr2.size = ${arr2.size}")
    println("err2.getError() = ${err2.getError()}")
    if (err2.isNull()) {
        println(-2)
        return -2
    }

    let bas3: ByteArrayStream = ByteArrayStream()
    bas3.write(Array<Byte>([1, 0, 0, 0, 6, 31, 32, 33, 34, 35, 36]))
    let parser3: Parser = Parser(r: bas3)
    let err3: GrpcError = recv(parser3, BaseCodec(), Stream(), C_DEFAULT_MESSAGELITE, 10, PayloadInfo())
    if (err3.isNull()) {
        println(-3)
        return -3
    }

    return 0
}