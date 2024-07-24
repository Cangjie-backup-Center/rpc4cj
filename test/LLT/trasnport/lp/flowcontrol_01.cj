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
    iw.onData(10)

    let iw2: InFlow = InFlow()
    iw2.newLimit(16)
    iw2.onData(10)

    return 0
}