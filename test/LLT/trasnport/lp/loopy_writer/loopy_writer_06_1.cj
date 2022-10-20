// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let framer: Framer = Framer(conn, 1024)

    var ssGoAwayHandler: Option<(GoAway) -> (Bool, GrpcError)> = defaultfunc2
    let lw: LoopyWriter = LoopyWriter(framer: framer, ssGoAwayHandler: ssGoAwayHandler)

    let any: CbItem = GoAway()
    var err: GrpcError = lw.handle(any)
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    var ssGoAwayHandler3: Option<(GoAway) -> (Bool, GrpcError)> = defaultfunc3
    let lw2: LoopyWriter = LoopyWriter(framer: framer, ssGoAwayHandler: ssGoAwayHandler3)
    err = lw2.handle(any)
    println("err.getError() = ${err.getError()}")
    if (err.isNull()) {
        println(-2)
        return -2
    }

    return 0
}

public func defaultfunc2(it: GoAway): (Bool, GrpcError) {
    return (true, GrpcError())
}

public func defaultfunc3(it: GoAway): (Bool, GrpcError) {
    return (true, GrpcError(2, "negative test"))
}
