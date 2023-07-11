// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from grpc import resolver.*
from grpc import resolver.dns.*
from std import sync.*
from std import time.*

var port: UInt16 = 0
main() {
    let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
    port = ss.port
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
        var con = dial("localhost:${port}")//reslove localhost with
        unregisterForTesting("dns")
    } catch (e: Exception) {
          println("reslove failed")
          return 1
    }

    return 0
}