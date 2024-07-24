// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*
public import compress.zlib.*
public import std.io.*


main (){

    var state: State = State()
    state = State(5, defaultAnyToAnyAndGrpcError, defaultAnyAndServerStreamToGrpcError)

    let st: ServerTransport = ServerHandlerTransport()
    let sw: ServerWorkerData = ServerWorkerData(st, Stream())
    sw.close()

    let sii: ServiceInfoInside = ServiceInfoInside()
    if (sii.isNull()) {
        println(-1)
        return -1
    }

    return 0
}
