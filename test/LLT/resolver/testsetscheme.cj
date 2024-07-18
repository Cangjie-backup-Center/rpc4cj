// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import rpc4cj.resolver.*
public import rpc4cj.resolver.dns.*
public import std.sync.*
public import std.time.*

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

var port: UInt16 = 0
main() {
    let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	ss.bind()
	port = portTrans(ss.localAddress.port)
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
    }
    sleep(Duration.second * 3)
    register(newDnsBuilder())
    resloverGet("dns")
    println(getDefaultScheme())
    setDefaultScheme("dns")
    println(getDefaultScheme())
    try{
        dial("localhost:${port}")//reslove localhost with
        unregisterForTesting("dns")
    } catch (e: Exception) {
          println("reslove failed")
          return 1
    }

    return 0
}