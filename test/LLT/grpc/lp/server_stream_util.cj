// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*

main (){

    UnaryHandler(defaultAnyToAnyAndGrpcError)
    let any: Any = 0
    let stss: ServerTransport = ServerHandlerTransport()
    let ss: ServerStream = ServerStream(stss: stss)
    var err: GrpcError = defaultAnyAndServerStreamToGrpcError(any, ss)
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    return 0
}