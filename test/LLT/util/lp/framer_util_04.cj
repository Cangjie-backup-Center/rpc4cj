// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import http2.frame.*
from grpc import util.*
from std import collection.*

main (){

    try {
        putUInt32(Array<UInt8>([1, 1]), 18, 1)
    } catch (e: Exception) {
        return 0
    }

    return 0
}