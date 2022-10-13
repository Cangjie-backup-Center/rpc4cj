// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*
from compress import zlib.*
from std import io.*


main (){

    var state: State = State()
    state = State(5, defaultAnyToAnyAndGrpcError, defaultAnyAndServerStreamToGrpcError)

    let st: ServerTransport = ServerHandlerTransport()
    let sw: ServerWorkerData = ServerWorkerData(st, Stream())
    sw.close()

    let sii: ServiceInfoInside = ServiceInfoInside()
    if (sii.isNull()) {
        println(-1)
        return -1
    }

    return 0
}
