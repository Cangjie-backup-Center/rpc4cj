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
    fr.allowIllegalReads = true

    var frame: Http2Frame = Http2Frame(mytypes: 0,
                                       myflags: FLAG_ACK,
                                       mystreamID: 0,
                                       padLength: 0,
                                       errorCode: 0,
                                       lastStream: 6,
                                       msg:"",
                                       streamDependency: 0,
                                       weight: 0,
                                       exclusive: false,
                                       promisedStream: 0,
                                       windowUpdate: 0)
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