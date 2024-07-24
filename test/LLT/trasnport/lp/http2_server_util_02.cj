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

        println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

        let lis2: GRPCServerSocket = lis

        if(!(lis == lis2)) {
            println(-1)
            return -1
        }

        if(lis != lis2) {
            println(-1)
            return -1
        }

        let timeout: Duration = Duration.second*(1)
        lis.setDeadline(timeout)

        lis.accept()

        lis.isClosed()
        lis.close()
    } catch (e: Exception) {
        return 0
    }

    return 0
}