// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
public import std.socket.*
public import net. tls.*
public import std.time.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*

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
