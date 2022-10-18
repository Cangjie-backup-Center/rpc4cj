// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from http2 import buffer.*
from http2 import frame.*
from grpc import util.*
from std import collection.*

main (){

    let data: Array<ByteBuffer> = Array<ByteBuffer>([ByteBuffer([1, 2, 3]), ByteBuffer([4, 5, 6])])

    let frame: Http2Frame = Http2Frame(myflags: 0, data: data)
    let arr: Array<UInt8> = getDataBuffer(frame)
    if (arr.size == 0) {
        println(-1)
        return -1
    }

    return 0
}