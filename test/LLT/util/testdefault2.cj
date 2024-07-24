// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*

main (){
    var err1 = defaultAnyToGrpcError("")
    if (err1.code != 0) {
        return 1
    }
    var err2 = defaultUInt32ToGrpcError(1)
    if (err2.code != 0) {
        return 1
    }
    var err3 = defaultServerInHandle("test")
    if (!err3.isNull()) {
        return 1
    }
    var (_, err4) = defaultAnyToAnyAndGrpcError("grpc")
    if (!err4.isNull()) {
        return 1
    }

    return 0
}