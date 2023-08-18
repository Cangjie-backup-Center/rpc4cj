// EXEC: cjc %import-path %L %l %f %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from protobuf import protobuf.*

var port: UInt16 = 0
main() {

	let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
    ss.bind()
    port = ss.localAddress.port

    println("ss=${ss.localAddress}")//127.0.0.1:50051/hello
    let gss: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

    var lis: HashMap<GRPCServerSocket, Bool> = HashMap<GRPCServerSocket, Bool>()
    lis.put(gss, false)

    var conns: HashMap<String, HashMap<ServerTransport, Bool>> = HashMap<String, HashMap<ServerTransport, Bool>>()

    var val: HashMap<ServerTransport, Bool> = HashMap<ServerTransport, Bool>()
    let st: ServerTransport = ServerHandlerTransport()
    val.put(st, false)

    conns.put("127.0.0.1", val)

    let server: Server = Server(lis: lis, conns: conns)
    try {
        server.gracefulStop()
    } catch (e: Exception) {
        println(e.message)
        return 0
    }

	return 1
}



