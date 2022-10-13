// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*

main (){
    let st: ServerTransport = ServerHandlerTransport()
    let st2 = st
    if (st != st2) {
        return -1
    }
    let st3: ServerTransport = ServerHandlerTransport()
    if (st == st3) {
        return -1
    }
    println(true)
    return 0
}