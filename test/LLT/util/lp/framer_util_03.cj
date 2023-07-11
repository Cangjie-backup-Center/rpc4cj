// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import http2.frame.*
from grpc import util.*
from std import collection.*

main (){

    let data: Array<UInt8> = Array<UInt8>([1, 1])

    var num: UInt32 = getUInt32(data)
    if (num == 0) {
        println(-1)
        return -1
    }

    try {
        putUInt32(data, 0, 0)
    } catch (e: Exception) {
        return 0
    }

    return 0
}