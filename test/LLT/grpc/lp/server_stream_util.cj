// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*

main (){

    let hu: UnaryHandler = UnaryHandler(defaultAnyToAnyAndGrpcError)
    let any: Any = 0
    let stss: ServerTransport = ServerHandlerTransport()
    let ss: ServerStream = ServerStream(stss: stss)
    var err: GrpcError = defaultAnyAndServerStreamToGrpcError(any, ss)
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    return 0
}