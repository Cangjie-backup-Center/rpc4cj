// EXEC: cjc %import-path %L %l %f %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import io.*

main (){

    let bas: ByteArrayStream = ByteArrayStream()
    bas.write(Array<Byte>([1, 0, 0, 0, 6, 31, 32, 33, 34, 35, 36]))
    let parser: Parser = Parser(r: bas)
    let (arr, err): (Array<UInt8>, GrpcError) = recvAndDecompress(parser, Stream(recvCompress: "abc"), 10, PayloadInfo())
    if (err.isNull()) {
        println(-1)
        return -1
    }


    let count: Int64 = 1024 * 1024
    let res: Array<Byte> = Array<Byte>(count, {i => UInt8(i % 256)})
    println("res.size = ${res.size}")

    let (data2, err2): (ArrayList<Byte>, GrpcError) = compress(ArrayList<Byte>(res))
    if (data2.size <= 0) {
        println(-2)
        return -2
    }
    println("data2.size = ${data2.size}")

    var buf: ArrayList<Byte> = ArrayList<Byte>(data2.size + 5)
    buf.append(1)
    putUInt32(buf, UInt32(data2.size))
    buf.appendAll(data2)

    let bas3: ByteArrayStream = ByteArrayStream()
    bas3.write(Array<Byte>(buf))
    let parser3: Parser = Parser(r: bas3)
    let (arr3, err3): (Array<UInt8>, GrpcError) = recvAndDecompress(parser3, Stream(recvCompress: "abc"), data2.size + 10, PayloadInfo())
    if (err3.isNull()) {
        println(-3)
        return -3
    }

    return 0
}