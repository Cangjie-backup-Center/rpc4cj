// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*
public import rpc4cj.transport.*
public import std.collection.*

main (){

    let frame: Frame = Frame(0, 0, FLAG_PRIORITY, 0)
    var bo: Bool = headersEnded(frame.flags)
    if (bo) {
        println(-5)
        return -5
    }
    bo = hasPriority(frame.flags)
    if (!bo) {
        println(-6)
        return -6
    }

    return 0
}