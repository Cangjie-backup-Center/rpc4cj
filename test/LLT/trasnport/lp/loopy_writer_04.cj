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
    let framer: Framer = Framer(conn, 1024)
    let lw: LoopyWriter = LoopyWriter(framer: framer)

    let any: CbItem = EarlyAbortStream()
    var err: GrpcError = lw.handle(any)
    if (err.isNull()) {
        println(-1)
        return -1
    }

    try {
        let lw2: LoopyWriter = LoopyWriter(side: 2, framer: framer)
        let any2: CbItem = EarlyAbortStream()
        lw2.handle(any2)
    } catch (e: Exception) {
        println("err")
    }


    return 0
}