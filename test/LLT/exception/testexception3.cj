// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import exceptions.*

main (){
    var err: ConnectionError = ConnectionError()
    var connectionerror: ConnectionError = ConnectionError("testerr", true, GrpcError(2,"testerr"))
    if (!connectionerror.error().equals("connection error: desc = testerr")) {
        return 1
    }
    if (!connectionerror.temporary()) {
        return 1
    }
    if (connectionerror.unwrap().getCode() != 2) {
        return 1
    }
    if (err.origin().isNull()) {
        return 1
    }
    if (connectionerror.origin().isNull()) {
        return 1
    }
    return 0
}