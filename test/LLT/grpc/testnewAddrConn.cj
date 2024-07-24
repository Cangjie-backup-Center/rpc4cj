// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import std.sync.*
public import std.time.*

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

main (){
    let ss: TcpServerSocket = TcpServerSocket(bindAt: 50055)
    ss.bind()
    var port1 = portTrans(ss.localAddress.port)
    let ss2: TcpServerSocket = TcpServerSocket(bindAt: 50056)
    ss2.bind()
    var port2 = portTrans(ss2.localAddress.port)
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
        let lis2: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss2))
        let server2: Server = Server()
        server2.serve(lis2)
	}

    sleep(Duration.second)

    var con = dial("127.0.0.1:${port1}")
    con.newAddrConn("127.0.0.1:${port2}")
    con.WaitForStateChange(ConState.IDLE)
    if (con.getState() != ConState.SHUTDOWN) {
        println(true)
        return 0
    }
    return 1
}