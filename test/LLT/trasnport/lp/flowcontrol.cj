// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*


main (){

    let iw: InFlow = InFlow()
    iw.newLimit(16)

    let iw1: InFlow = InFlow()
    iw1.maybeAdjust(2147483650)

    let iw2: InFlow = InFlow()
    iw2.newLimit(16)
    iw2.maybeAdjust(2)

    let iw3: InFlow = InFlow()
    iw3.newLimit(200)
    iw3.maybeAdjust(2147483646)

    return 0
}