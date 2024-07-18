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
    try {
        let (arr, _): (Array<UInt8>, GrpcError) = fr.writeContinuation(0, true, Array<UInt8>())
        if(arr.size > 0) {
            println(-1)
            return -1
        }
        fr.writeContinuation(3, true, Array<UInt8>())
        return 0
    } catch (e: Exception) {
        return 0
    }
}