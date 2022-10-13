// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from http2 import hpack.*
from http2 import frame.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from net import tls.*
from std import time.*

var port: UInt16 = 0
main (){
    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", port)))

    let bf: BufWriter = BufWriter(16, conn)
    bf.directReadWrite = false
    let src: Array<UInt8> = Array<UInt8>([0, 1, 2, 3, 4, 5, 6, 7, 8, 9])
    let (num, err0): (Int64, GrpcError) = bf.write(src)
    if (num == 0) {
        println(-1)
        return -1
    }

    let (num2, err2): (Int64, GrpcError) = bf.read(Array<UInt8>(1024, item: 0))
    if (num2 != -1) {
        println(-2)
        return -2
    }

    let mhf: MetaHeadersFrame = MetaHeadersFrame()
    if (!mhf.isNull()) {
        println(-3)
        return -3
    }

    let arr: Array<HeaderField> = mhf.pseudoFields()
    if (arr.size != 0) {
        println(-4)
        return -4
    }

    mhf.fields.append(HeaderField(":status", "200"))
    mhf.fields.append(HeaderField(":method", "post"))
    var err: GrpcError = mhf.checkPseudos()
    if (err.isNull()) {
        println(-5)
        return -5
    }

    //var fields2: ArrayList<HeaderField> = ArrayList<HeaderField>()
    mhf.fields.append(HeaderField("abc", "200"))
    err = mhf.checkPseudos()
    if (err.isNull()) {
        println(-6)
        return -6
    }

    mhf.fields.append(HeaderField(":status", "200"))
    mhf.fields.append(HeaderField(":status", "404"))
    err = mhf.checkPseudos()
    if (err.isNull()) {
        println(-7)
        return -7
    }

    let (str2, err8): (String, GrpcError) = decodeMetadataHeader("dsrjgpow34-bin", "123")
    if (err8.isNull()) {
        println(-8)
        return -8
    }

    return 0
}