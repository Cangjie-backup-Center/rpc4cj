// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from http2 import buffer.*
from http2 import frame.*
from grpc import util.*
from std import collection.*

main (){

    let frame: Http2Frame = Http2Frame(myflags: 0, mystreamID: 3)
    var arr: Array<UInt8> = getDataBuffer(frame)
    if (arr.size != 0) {
        println(-1)
        return -1
    }
    let frame2: Http2Frame = Http2Frame(myflags: 0)
    arr = getDataBuffer(frame2)
    if (arr.size != 0) {
        println(-2)
        return -2
    }

    let data: Array<ByteBuffer> = Array<ByteBuffer>([ByteBuffer([1, 2, 3]), ByteBuffer([4, 5, 6])])

    let frame3: Http2Frame = Http2Frame(myflags: 0, data: data)
    arr = getDataBuffer(frame3)
    if (arr.size == 0) {
        println(-3)
        return -3
    }

    return 0
}