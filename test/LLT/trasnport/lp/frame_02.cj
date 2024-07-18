// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

public import std.socket.*
public import std.io.*

var port: UInt16 = 0
main (){

    let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
    ss.bind()
    port = ss.localAddress.port
    spawn{ =>
        handleServer(ss)
    }

    let client: TcpSocket = TcpSocket("127.0.0.1", port)
    client.connect()
    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(client))
    let fr: Framer = Framer(conn, 1024)

    //返回err是空--0
    let num_kong: Int64 = 11
    for (i in 0..29) {
        let (_, _, err): (Frame, Bool, GrpcError) = fr.readFrame()
        if (i < num_kong && !err.isNull()) {
            println("i = ${i}, err = ${err.getError()}")
            return -1
        }
        if (i >= num_kong && err.isNull()) {
            println("i = ${i}, err = ${err.getError()}")
            return -2
        }
    }
    println("end")

    return 0
}

func handleServer(ss: TcpServerSocket): Unit {


    let server: TcpSocket = ss.accept()

    //处理后err是空
    let unknownFrame: Array<UInt8> = Array<UInt8>([0, 0, 0, 10, 0, 0, 0, 0, 0])
    let data_pad: Array<UInt8> = Array<UInt8>([0, 0, 10, 0, 8, 0, 0, 0, 1, 2, 0, 0, 0, 5, 10, 3, 115, 0, 0])
    let priorityFrame: Array<UInt8> = Array<UInt8>([0, 0, 5, 2, 0, 0, 0, 0, 1, 0, 0, 0, 2, 5])
    let rst: Array<UInt8> = Array<UInt8>([0, 0, 4, 3, 0, 0, 0, 0, 1, 0, 0, 0, 2])
    let push_1: Array<UInt8> = Array<UInt8>([0, 0, 6, 5, 0, 0, 0, 0, 1, 0, 0, 0, 2, 2, 0])
    let push_2: Array<UInt8> = Array<UInt8>([0, 0, 7, 5, 8, 0, 0, 0, 1, 2, 0, 0, 0, 2, 0, 0])
    let ping: Array<UInt8> = Array<UInt8>([0, 0, 8, 6, 0, 0, 0, 0, 0, 2, 4, 16, 16, 9, 14, 7, 7])
    let goaway: Array<UInt8> = Array<UInt8>([0, 0, 9, 7, 0, 0, 0, 0, 0, 2, 4, 16, 16, 9, 14, 7, 7, 0])
    let continuation: Array<UInt8> = Array<UInt8>([0, 0, 10, 9, 0, 0, 0, 0, 1, 0, 0, 0, 0, 5, 10, 3, 115, 115, 115])
    let _: Array<UInt8> = Array<UInt8>([0, 0, 21, 1, 28, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 136, 95, 139, 29, 117, 208, 98, 13, 38, 61, 76, 77, 101, 100, 0])
    let headers_1: Array<UInt8> = Array<UInt8>([0, 0, 16, 1, 12, 0, 0, 0, 1, 1, 136, 95, 139, 29, 117, 208, 98, 13, 38, 61, 76, 77, 101, 100, 0])
    let headers_2: Array<UInt8> = Array<UInt8>([0, 0, 19, 1, 36, 0, 0, 0, 1, 0, 0, 0, 2, 1, 136, 95, 139, 29, 117, 208, 98, 13, 38, 61, 76, 77, 101, 100])
    server.write(unknownFrame)//unknownFrame-10
    server.write(data_pad)//data_pad
    server.write(priorityFrame)//priority帧
    server.write(rst)//RSTStream帧
    server.write(push_1)//PushPromise帧
    server.write(push_2)//PushPromise帧
    server.write(ping)//ping
    server.write(goaway)//GoAway
    server.write(continuation)//Continuation
    server.write(headers_1)//headers
    server.write(headers_2)//headers

    //处理后err包含错误信息
    let data_err: Array<UInt8> = Array<UInt8>([0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 10, 3, 115, 115, 115])
    let headers_err: Array<UInt8> = Array<UInt8>([0, 0, 14, 1, 4, 0, 0, 0, 0, 136, 95, 139, 29, 117, 208, 98, 13, 38, 61, 76, 77, 101, 100])
    let priorityFrame_1: Array<UInt8> = Array<UInt8>([0, 0, 5, 2, 0, 0, 0, 0, 0, 0, 0, 0, 2, 5])
    let priorityFrame_2: Array<UInt8> = Array<UInt8>([0, 0, 4, 2, 0, 0, 0, 0, 1, 0, 0, 0, 2])
    let rst_1: Array<UInt8> = Array<UInt8>([0, 0, 4, 3, 0, 0, 0, 0, 0, 0, 0, 0, 2])
    let rst_2: Array<UInt8> = Array<UInt8>([0, 0, 5, 3, 0, 0, 0, 0, 1, 0, 0, 0, 2, 1])
    let settings_1: Array<UInt8> = Array<UInt8>([0, 0, 6, 4, 1, 0, 0, 0, 0, 0, 5, 0, 0, 64, 0])
    let settings_2: Array<UInt8> = Array<UInt8>([0, 0, 0, 4, 1, 0, 0, 0, 1])
    let settings_3: Array<UInt8> = Array<UInt8>([0, 0, 7, 4, 0, 0, 0, 0, 0, 0, 5, 0, 0, 64, 0, 0])
    let push: Array<UInt8> = Array<UInt8>([0, 0, 6, 5, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0])
    let ping_1: Array<UInt8> = Array<UInt8>([0, 0, 7, 6, 0, 0, 0, 0, 0, 2, 4, 16, 16, 9, 14, 7])
    let ping_2: Array<UInt8> = Array<UInt8>([0, 0, 8, 6, 0, 0, 0, 0, 1, 2, 4, 16, 16, 9, 14, 7, 7])
    let goaway_1: Array<UInt8> = Array<UInt8>([0, 0, 9, 7, 0, 0, 0, 0, 1, 2, 4, 16, 16, 9, 14, 7, 7, 0])
    let goaway_2: Array<UInt8> = Array<UInt8>([0, 0, 7, 7, 0, 0, 0, 0, 0, 2, 4, 16, 16, 9, 14, 7])
    let window_uodate_1: Array<UInt8> = Array<UInt8>([0, 0, 5, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    let window_uodate_2: Array<UInt8> = Array<UInt8>([0, 0, 4, 8, 0, 0, 0, 0, 1, 0, 0, 0, 0])
    let window_uodate_3: Array<UInt8> = Array<UInt8>([0, 0, 4, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    let continuation_1: Array<UInt8> = Array<UInt8>([0, 0, 10, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 10, 3, 115, 115, 115])
    server.write(data_err)//data_err
    server.write(headers_err)//data_err
    server.write(priorityFrame_1)//priority帧
    server.write(priorityFrame_2)//priority帧
    server.write(rst_1)//RSTStreamFrame帧
    server.write(rst_2)//RSTStreamFrame帧
    server.write(settings_1)//settings
    server.write(settings_2)//settings
    server.write(settings_3)//settings
    server.write(push)//PushPromise帧
    server.write(ping_1)//ping
    server.write(ping_2)//ping
    server.write(goaway_1)//GoAway
    server.write(goaway_2)//GoAway
    server.write(window_uodate_1)//window_uodate
    server.write(window_uodate_2)//window_uodate
    server.write(window_uodate_3)//window_uodate
    server.write(continuation_1)//Continuation
}
