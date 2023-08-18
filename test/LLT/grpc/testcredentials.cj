// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from std import collection.*
from std import socket.*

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