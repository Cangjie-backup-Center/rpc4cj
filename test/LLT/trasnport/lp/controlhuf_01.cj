// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*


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
    ControlBuffer(list: list)

    return 0
}