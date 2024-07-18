// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*

main () {
    var bg = Begin()
    bg.isRPCStats()
    if (bg.isClient()) {
        return 1
    }
    var ed = End()
    ed.isRPCStats()
    if (ed.isClient()) {
        return 1
    }
    var ih = InHeader()
    ih.isRPCStats()
    if (ih.isClient()) {
        return 1
    }
    var oh = OutHeader()
    oh.isRPCStats()
    if (oh.isClient()) {
        return 1
    }
    var cb = ConnBegin()
    cb.isConnStats()
    if (cb.isClient()) {
        return 1
    }
    var ce = ConnEnd()
    ce.isConnStats()
    if (ce.isClient()) {
        return 1
    }
    return 0
}