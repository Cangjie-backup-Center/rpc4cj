// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.http2.frame.*
public import rpc4cj.util.*
public import std.collection.*

main (){

    try {
        putUInt32(Array<UInt8>([1, 1]), 18, 1)
    } catch (e: Exception) {
        return 0
    }

    return 0
}