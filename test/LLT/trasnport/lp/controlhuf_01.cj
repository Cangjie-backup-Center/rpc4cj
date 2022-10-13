// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*


main (){

    let iw: ControlBuffer = ControlBuffer()
    iw.finish()

    let err: GrpcError = GrpcError(GrpcUnknown, "pad length too large")

    let iw2: ControlBuffer = ControlBuffer(err: err)
    iw2.finish()

    let list: ItemList<CbItem> = ItemList<CbItem>()
    list.append(EarlyAbortStream())
    list.append(CleanupStream())
    list.append(GoAway())
    list.append(IncomingGoAway())
    let iw3: ControlBuffer = ControlBuffer(list: list)

    return 0
}