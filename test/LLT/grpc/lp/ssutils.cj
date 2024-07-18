// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

main (){
    let si: ServerInHandle = ServerInHandle(defaultSE)

    if (si.isNull()) {
        return -1
    }
    
    return 0
}

func defaultSE(_: String): GrpcError {
    return GrpcError()
}