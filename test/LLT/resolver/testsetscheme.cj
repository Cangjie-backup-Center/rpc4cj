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