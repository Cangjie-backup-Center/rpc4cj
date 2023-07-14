// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import exceptions.*

main (){
    var err: GrpcError = GrpcError(1, "errtest")
    if (err.isNull()) {
        return 1
    }
    if (err.message() != "errtest") {
        return 1
    }
    if (err.getCode() != 1) {
        return 1
    }
    if (!err.getError().equals("err code is [1], errtest")) {
        return 1
    }
    return 0
}