// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import std.collection.*
public import std.socket.*

main(): Int64 {
    let socket: TcpSocket = TcpSocket("127.0.0.1", 8080)
    var itc: InsecureTC = InsecureTC()
    var (socket2,_) = itc.clientHandshake("test", socket)
    itc.info()
    itc.clone()
    itc.overrideServerName("test")
    try {
        itc.serverHandshake(socket2)
    } catch (e: Exception) {
        return 1
    }
    return 0
}