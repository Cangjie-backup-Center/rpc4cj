// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*

from http2 import hpack.*

from std import io.*
from std import socket.*
from std import collection.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn, directReadWrite: false)
    writer.directReadWrite = false
    //let framer: Framer = Framer(conn, 1024)
    let framer: Framer = Framer(ByteArrayStream(), writer)

    let os: OutStream = OutStream(state: 1)
    var estdStreams: HashMap<UInt32, OutStream> = HashMap<UInt32, OutStream>()
    estdStreams.put(3, os)
    let lw: LoopyWriter = LoopyWriter(side: 0, oiws: 10, sendQuota: 3, estdStreams: estdStreams, framer: framer)

    let any: CbItem = HeaderFrame(streamID: 3, hf: Array<HeaderField>(),
                                  endStream: true, cleanup: CleanupStream(),
                                  isClient: false, isServer: false,
                                  initStream: defaultUInt32ToGrpcError2,
                                  onOrphaned: defaultErrorToUnit,
                                  onWrite: defaultUnitToUnit, wq: WriteQuota (0))

    var err: GrpcError = lw.handle(any)
    println("err.getError() = ${err.getError()}")
    let ec = ConnectionError("", true, GrpcError())
    println("ec.getError() = ${ec.getError()}")
    if (err.isNull()) {
        println(-1)
        return -1
    }

    let any2: CbItem = HeaderFrame(streamID: 3, hf: Array<HeaderField>(),
                                  endStream: true, cleanup: CleanupStream(),
                                  isClient: false, isServer: false,
                                  initStream: defaultUInt32ToGrpcError3,
                                  onOrphaned: defaultErrorToUnit,
                                  onWrite: defaultUnitToUnit, wq: WriteQuota (0))

    err = lw.handle(any2)
    if (!err.isNull()) {
        println(-2)
        return -2
    }

    let any3: CbItem = HeaderFrame(streamID: 3, hf: Array<HeaderField>(),
                                  endStream: true, cleanup: CleanupStream(),
                                  isClient: false, isServer: false,
                                  initStream: defaultUInt32ToGrpcError,
                                  onOrphaned: defaultErrorToUnit,
                                  onWrite: defaultUnitToUnit, wq: WriteQuota (0))

    err = lw.handle(any3)
    if (!err.isNull()) {
        println(-3)
        return -3
    }

    return 0
}

public func defaultUInt32ToGrpcError2(it: UInt32): GrpcError {
    return ConnectionError("", true, GrpcError())
}

public func defaultUInt32ToGrpcError3(it: UInt32): GrpcError {
    return ConnectionError()
}
