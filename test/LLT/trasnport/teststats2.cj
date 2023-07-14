// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from std import time.*

main () {
    var bg = InPayload(payload: "")
    var obg = OutPayload(payload: "")
    bg.isRPCStats()
    if (bg.isClient()) {
        return 1
    }
    var pl = OutPayload.getOutPayload(false,"",Array<UInt8>(),Array<UInt8>(),DateTime.now())
    pl.isRPCStats()
    if (pl.isClient()) {
        return 1
    }
    var tr = OutTrailer()
    tr.isRPCStats()
    if (tr.isClient()) {
        return 1
    }
    return 0
}