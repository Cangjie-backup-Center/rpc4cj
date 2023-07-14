// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*

main (){
    var cs1 = ConState.IDLE
    var cs2 = ConState.CONNECTING
    var cs3 = ConState.READY
    var cs4 = ConState.TRANSIENT_FAILURE
    var cs5 = ConState.SHUTDOWN
    var cs6 = ConState.INVALID_STATE
    if(cs1 == cs2) {
        println(false)
    }
    if(cs2 != cs3) {
        println(false)
    }
    println(false)
}