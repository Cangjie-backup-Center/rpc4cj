// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

public import std.socket.*
public import std.io.*
public import rpc4cj.http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
    let fr: Framer = Framer(conn, 1024)
    Framer(conn, -1024, reader: ByteArrayStream())
    try {
        fr.writePing(false, Array<UInt8>([2, 4, 16, 16, 9, 14, 7, 7]))
        return 0
    } catch (e: Exception) {
        return 0
    }
}