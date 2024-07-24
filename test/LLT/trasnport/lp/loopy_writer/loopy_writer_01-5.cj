// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*

public import rpc4cj.http2.hpack.*

public import std.io.*
public import std.socket.*
public import std.collection.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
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