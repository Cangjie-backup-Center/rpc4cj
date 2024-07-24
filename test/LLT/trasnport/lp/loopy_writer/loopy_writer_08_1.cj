// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*
public import std.collection.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
    let framer: Framer = Framer(conn, 1024)

    let os: OutStream = OutStream(state: 2)
    var estdStreams: HashMap<UInt32, OutStream> = HashMap<UInt32, OutStream>()
    estdStreams.put(2, os)

    let lw: LoopyWriter = LoopyWriter(estdStreams: estdStreams, framer: framer)

    let df: DataFrameCbItem = DataFrameCbItem(streamID: 3)

    let err: GrpcError = lw.handle(df)
    println("err.getError() = ${err.getError()}")
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    return 0
}
