// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
from std import socket.*
from net import tls.*
from std import time.*
from rpc4cj import grpc.*
from rpc4cj import transport.*

main () {
    var serverenum = GRPCServer.GrpcSocketS(TcpServerSocket(bindAt: 10000))
    serverenum.close()
    if (!serverenum.isClosed()) {
        return 1
    }
    try {
        serverenum.accept(Duration.second)
    } catch (e: Exception) {
        return 0
    }
    return 1
}
