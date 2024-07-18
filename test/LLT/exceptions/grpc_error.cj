// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.exceptions.*

main (){
    var err: StreamError = StreamError(cause: GrpcError(2, "has an error."))
    let str: String = err.getError()
    if (!str.contains("stream error: stream ID = 0")) {
        return 1
    }

    return 0
}