// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import exceptions.*

main (){
    var err: ConnectionError = ConnectionError()
    var connectionerror: ConnectionError = ConnectionError("testerr", true, GrpcError(2,"testerr"))
    println(connectionerror.error())
    if (!connectionerror.error().equals("connection error: desc = ConnectionError testerr")) {
        return 1
    }
    if (!connectionerror.temporary()) {
        return 2
    }
    if (connectionerror.unwrap().getCode() != 2) {
        return 3
    }
    if (err.origin().isNull()) {
        return 4
    }
    if (connectionerror.origin().isNull()) {
        return 5
    }
    return 0
}