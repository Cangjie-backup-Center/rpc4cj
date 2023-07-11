// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*

from grpc import http2.hpack.*

from std import io.*
from std import socket.*
from std import collection.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let framer: Framer = Framer(conn, 1024)

    let os: OutStream = OutStream(state: 2)
    var estdStreams: HashMap<UInt32, OutStream> = HashMap<UInt32, OutStream>()
    estdStreams.put(3, os)
    let lw: LoopyWriter = LoopyWriter(side: 2, oiws: 10, sendQuota: 3, estdStreams: estdStreams, framer: framer)

    let any: CbItem = HeaderFrame(streamID: 3, hf: Array<HeaderField>(),
                                  endStream: true, cleanup: CleanupStream(),
                                  isClient: false, isServer: false,
                                  initStream: defaultUInt32ToGrpcError,
                                  onOrphaned: defaultErrorToUnit,
                                  onWrite: defaultUnitToUnit, wq: WriteQuota (0))

    let err: GrpcError = lw.handle(any)
    println("err.getError() = ${err.getError()}")
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    return 0
}