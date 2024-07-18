// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*
public import net. tls.*
public import std.time.*

var port: UInt16 = 0
main (){
    try {
        let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
        ss.bind()
        port = ss.localAddress.port

        let timeout: Duration = Duration.second*(1)
        let gs = GrpcSocketS(ss)
        gs.isClosed()
        gs.accept(timeout)
    } catch (e: Exception) {
        return 0
    }

    return -1
}