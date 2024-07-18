// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*

main (){

    println("a")

    let socket: TcpSocket = TcpSocket("127.0.0.1", 0)
    let sc = GRPCConn.SocketConn(socket)
    let conn: GRPCConnSocket = GRPCConnSocket(sc)
    //socket.close()
    println("b")


    var bw: BufWriter = BufWriter(0, conn, err: GrpcError())

    var src: Array<UInt8> = Array<UInt8>()
    var res = bw.write(src)//(Int64, GrpcError)
    println("c")

    if (res[1].isNull()) {
        println(1)
        return 1
    }

    bw = BufWriter(10, conn)
    println("d")

    src = Array<UInt8>(30, item: 96)

    /*
    res = bw.write(src)//(Int64, GrpcError)
    println("e")

    if (res[1].isNull()) {
        println(2)
        return 2
    }
    */

    println("end")
    return 0
}