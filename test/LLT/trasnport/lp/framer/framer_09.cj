// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import io.*
from std import socket.*
from rpc4cj import http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn)
    let fr: Framer = Framer(ByteArrayStream(), writer)
    fr.allowIllegalReads = true

    var frame: GrpcHeadersFrame = GrpcHeadersFrame(0, FLAG_ACK, 0, Array<UInt8>())
    let (mf, flag, err): (MetaHeadersFrame, Bool, GrpcError) = fr.readMetaFrame(frame)
    if (err.isNull()) {
        println(-1)
        return -1
    }

    fr.allowIllegalReads = false

    let (mf2, flag2, err2): (MetaHeadersFrame, Bool, GrpcError) = fr.readMetaFrame(frame)
    if (err2.isNull()) {
        println(-2)
        return -2
    }

    return 0
}