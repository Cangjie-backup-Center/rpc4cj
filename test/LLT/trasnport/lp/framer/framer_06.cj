// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import io.*
from std import socket.*
from http2 import frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn, directReadWrite: false)
    let fr: Framer = Framer(ByteArrayStream(), writer)
    let (arr, err): (Array<UInt8>, GrpcError) = fr.writePing(true, Array<UInt8>([2, 4, 16, 16, 9, 14, 7, 7]))
    if (arr.size <= 0) {
        println(-1)
        return -1
    }

    let (arr2, err2): (Array<UInt8>, GrpcError) = fr.writeHeaders(3, Array<UInt8>(), true, true, 10)
    if (arr2.size <= 0) {
        println(-2)
        return -2
    }

    let (arr3, err3): (Array<UInt8>, GrpcError) = fr.writeData(0, true, Array<UInt8>([96, 97, 98]))
    if (arr3.size > 0) {
        println(-3)
        return -3
    }

    let (arr4, err4): (Array<UInt8>, GrpcError) = fr.writeDataPadded(3, true, Array<UInt8>(), Array<UInt8>(300, item: 0))
    if (arr4.size > 0) {
        println(-4)
        return -4
    }

    let (arr5, err5): (Array<UInt8>, GrpcError) = fr.writeDataPadded(3, true, Array<UInt8>(), Array<UInt8>([96, 97, 98]))
    if (arr5.size > 0) {
        println(-5)
        return -5
    }

    let (arr6, err6): (Array<UInt8>, GrpcError) = fr.writeDataPadded(3, true, Array<UInt8>([96, 97, 98]), Array<UInt8>(8, item: 0))
    if (arr6.size <= 0) {
        println(-6)
        return -6
    }


    return 0
}