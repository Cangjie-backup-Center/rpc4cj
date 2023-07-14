// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import http2.frame.*
from rpc4cj import util.*
from std import collection.*

main (){

    let msg: String = "%"

    let str: String = encodeGrpcMessageUnchecked(msg)
    if (str.size == 0) {
        println(-1)
        return -1
    }

    return 0
}