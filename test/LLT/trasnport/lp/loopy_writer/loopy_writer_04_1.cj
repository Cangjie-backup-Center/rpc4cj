// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*

main (){
    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn)
    //let framer: Framer = Framer(conn, 1024)
    let framer: Framer = Framer(ByteArrayStream(), writer)

    let lw: LoopyWriter = LoopyWriter(side: 2, framer: framer)

    let any: CbItem = EarlyAbortStream(httpStatus: 404,
                                       streamID: 3,
                                       contentSubtype: "",
                                       status: NULL_ERR,
                                       rst: true)
    var err: GrpcError = lw.handle(any)
    println("err.getError() = ${err.getError()}")
    if (err.isNull()) {
        println(-1)
        return -1
    }


    return 0
}