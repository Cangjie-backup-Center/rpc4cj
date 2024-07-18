// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*


main (){
    let iw: OutStreamList = OutStreamList()
    iw.enqueue(OutStream(isNone: true))
    iw.dequeue()

    return 0
}