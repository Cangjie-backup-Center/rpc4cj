// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let framer: Framer = Framer(conn, 1024)
    let lw: LoopyWriter = LoopyWriter(framer: framer, draining: true)

    let any: CbItem = testabc()
    var err: GrpcError = lw.handle(any)
    if (err.isNull()) {
        println(-1)
        return -1
    }

    let any2: CbItem = CleanupStream()
    err = lw.handle(any2)
    if (err.isNull()) {
        println(-2)
        return -2
    }

    let any3: CbItem = CleanupStream(rst: true)
    err = lw.handle(any3)
    if (err.isNull()) {
        println(-3)
        return -3
    }

    return 0
}

public class testabc <: CbItem {
    public func isTransportResponseFrame(): Bool {
        return false
    }
}
