// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from rpc4cj import resolver.*
from rpc4cj import resolver.dns.*
from std import sync.*
from std import time.*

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