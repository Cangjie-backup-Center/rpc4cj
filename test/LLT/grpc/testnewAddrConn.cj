// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*

main (){
    var con = dial("192.168.245.129:50051")
    con.newAddrConn("192.168.245.129:50055")
    con.WaitForStateChange(ConState.IDLE)
    if (con.getState() != ConState.SHUTDOWN) {
        println(true)
    }
    println(false)
}