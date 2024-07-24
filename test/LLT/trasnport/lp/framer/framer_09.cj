// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.io.*
public import std.socket.*
public import rpc4cj.http2.frame.*

main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn)
    let fr: Framer = Framer(ByteArrayStream(), writer)
    fr.allowIllegalReads = true

    var frame: GrpcHeadersFrame = GrpcHeadersFrame(0, FLAG_ACK, 0, Array<UInt8>())
    let (_, _, err): (MetaHeadersFrame, Bool, GrpcError) = fr.readMetaFrame(frame)
    if (err.isNull()) {
        println(-1)
        return -1
    }

    fr.allowIllegalReads = false

    let (_, _, err2): (MetaHeadersFrame, Bool, GrpcError) = fr.readMetaFrame(frame)
    if (err2.isNull()) {
        println(-2)
        return -2
    }

    return 0
}