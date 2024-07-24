// EXEC: cjc %import-path %L %l %f %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.io.*

main (){

    let bas: ByteArrayStream = ByteArrayStream()
    bas.write(Array<Byte>([1, 0, 0, 0, 6, 31, 32, 33, 34, 35, 36]))
    let parser: Parser = Parser(r: bas)
    let (_, err): (Array<UInt8>, GrpcError) = recvAndDecompress(parser, Stream(recvCompress: "abc"), 10, PayloadInfo())
    if (err.isNull()) {
        println(-1)
        return -1
    }


    let count: Int64 = 1024 * 1024
    let res: Array<Byte> = Array<Byte>(count, {i => UInt8(i % 256)})
    println("res.size = ${res.size}")

    let (data2, _): (Array<Byte>, GrpcError) = compressGRPC(res)
    if (data2.size <= 0) {
        println(-2)
        return -2
    }
    println("data2.size = ${data2.size}")

    var buf: Array<Byte> = Array<Byte>(data2.size + 5, item: 0)
    buf[0] = 1
    putUInt32(buf, UInt32(data2.size), 1)

    let bas3: ByteArrayStream = ByteArrayStream()
    bas3.write(buf)
    let parser3: Parser = Parser(r: bas3)
    let (_, err3): (Array<UInt8>, GrpcError) = recvAndDecompress(parser3, Stream(recvCompress: "abc"), data2.size + 10, PayloadInfo())
    if (err3.isNull()) {
        println(-3)
        return -3
    }

    return 0
}