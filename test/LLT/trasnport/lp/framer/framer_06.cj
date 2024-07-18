// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.io.*
public import std.socket.*
public import rpc4cj.http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn)
    let fr: Framer = Framer(ByteArrayStream(), writer)
    let (arr, _): (Array<UInt8>, GrpcError) = fr.writePing(true, Array<UInt8>([2, 4, 16, 16, 9, 14, 7, 7]))
    if (arr.size <= 0) {
        println(-1)
        return -1
    }

    let (arr2, _): (Array<UInt8>, GrpcError) = fr.writeHeaders(3, Array<UInt8>(), true, true, 10)
    if (arr2.size <= 0) {
        println(-2)
        return -2
    }

    let (arr3, _): (Array<UInt8>, GrpcError) = fr.writeData(0, true, Array<UInt8>([96, 97, 98]))
    if (arr3.size > 0) {
        println(-3)
        return -3
    }

    let (arr4, _): (Array<UInt8>, GrpcError) = fr.writeDataPadded(3, true, Array<UInt8>(), Array<UInt8>(300, item: 0))
    if (arr4.size > 0) {
        println(-4)
        return -4
    }

    let (arr5, _): (Array<UInt8>, GrpcError) = fr.writeDataPadded(3, true, Array<UInt8>(), Array<UInt8>([96, 97, 98]))
    if (arr5.size > 0) {
        println(-5)
        return -5
    }

    let (arr6, _): (Array<UInt8>, GrpcError) = fr.writeDataPadded(3, true, Array<UInt8>([96, 97, 98]), Array<UInt8>(8, item: 0))
    if (arr6.size <= 0) {
        println(-6)
        return -6
    }


    return 0
}