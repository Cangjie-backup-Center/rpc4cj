// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*

main (){
    var cs1 = ConState.IDLE
    var cs2 = ConState.CONNECTING
    var cs3 = ConState.READY
    var _ = ConState.TRANSIENT_FAILURE
    var _ = ConState.SHUTDOWN
    var _ = ConState.INVALID_STATE
    if(cs1 == cs2) {
        println(false)
    }
    if(cs2 != cs3) {
        println(false)
    }
    println(false)
}