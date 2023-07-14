// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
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