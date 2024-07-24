// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.transport.*
public import rpc4cj.grpc.*
public import std.sync.*
public import std.time.*

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

main (){
    let ss: TcpServerSocket = TcpServerSocket(bindAt: 0)
    ss.bind()
    var port = portTrans(ss.localAddress.port)
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
	}

    sleep(Duration.second)

    var con = dial("127.0.0.1:${port}")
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