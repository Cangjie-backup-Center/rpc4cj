// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.http2.frame.*
public import rpc4cj.util.*
public import std.collection.*

main (){

    let data: Array<UInt8> = Array<UInt8>([1, 1])

    var num: UInt32 = getUInt32(data)
    if (num == 0) {
        println(-1)
        return -1
    }

    try {
        putUInt16(data, 0, 1)
    } catch (e: Exception) {
        return 0
    }

    return 0
}