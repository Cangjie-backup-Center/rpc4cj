// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from grpc import transport.*
from grpc import grpc.*

main (){
    let ss: SocketServer = SocketServer(TCP, "127.0.0.1", 50055)
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
	}

    sleep(3 * 1000 * 1000 * 1000)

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