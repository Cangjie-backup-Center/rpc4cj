// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*

main (){
    var cs1 = ConState.IDLE
    var cs2 = ConState.CONNECTING
    var cs3 = ConState.READY
    var cs4 = ConState.TRANSIENT_FAILURE
    var cs5 = ConState.SHUTDOWN
    var cs6 = ConState.INVALID_STATE
    println(cs1.toString()=="IDLE")
    println(cs2.toString()=="CONNECTING")
    println(cs3.toString()=="READY")
    println(cs4.toString()=="TRANSIENT_FAILURE")
    println(cs5.toString()=="SHUTDOWN")
    println(cs6.toString()=="INVALID_STATE")
}