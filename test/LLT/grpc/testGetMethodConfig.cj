// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from rpc4cj import transport.*
from rpc4cj import grpc.*
from std import sync.*
from std import time.*

main (){
    let ss: SocketServer = SocketServer(TCP, "127.0.0.1", 50055)
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
	}

    sleep(Duration.second)

    var con = dial("127.0.0.1:50055")
    try {
        MethodConfig()
        RetryPolicy()
        con.GetMethodConfig("/helloworld.Greeter/SayHello")
        ()
    } catch(e: NoneValueException) {
        println("none method")
    } catch(e: Exception) {
        println(e.message)
        return 0
    }
    return 1
}