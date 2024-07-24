// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*
public import std.socket.*
public import rpc4cj.http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
    let fr: Framer = Framer(conn, 1024)

    fr.allowIllegalReads = true

    let ERROR_FRAME: Frame = Frame(0, 1, 0, 0)
    var err: GrpcError = fr.checkFrameOrder(ERROR_FRAME)

    if (!err.isNull()) {
        println(-1)
        return -1
    }

    fr.allowIllegalReads = false
    err = fr.checkFrameOrder(ERROR_FRAME)
    if (!err.isNull()) {
        println(-2)
        return -2
    }

    return 0
}