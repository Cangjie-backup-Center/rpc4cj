// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

public import std.socket.*
public import std.io.*

var port: UInt16 = 0
main (){

    let frame: Frame = Frame(10, 20, 0, 1)
    let str: String = frame.toString()
    if (!str.contains("length = 10")) {
        println(-1)
        return -1
    }

    println("end")

    return 0
}