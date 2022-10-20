// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from std import collection.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let framer: Framer = Framer(conn, 1024)
    let lw: LoopyWriter = LoopyWriter(framer: framer)

    let any: CbItem = IncomingWindowUpdate()
    var err: GrpcError = lw.handle(any)
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    let any2: CbItem = IncomingWindowUpdate(streamID: 3)
    err = lw.handle(any2)
    if (!err.isNull()) {
        println(-2)
        return -2
    }

    let os: OutStream = OutStream(state: 2)
    var estdStreams: HashMap<UInt32, OutStream> = HashMap<UInt32, OutStream>()
    estdStreams.put(3, os)
    let lw2: LoopyWriter = LoopyWriter(oiws: 10, sendQuota: 3, estdStreams: estdStreams, framer: framer)
    err = lw2.handle(any2)
    if (!err.isNull()) {
        println(-2)
        return -2
    }

    return 0
}