// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*


main (){
    let rb: RecvBufferReader = RecvBufferReader()
    if(rb.length != -1) {
        println(-1)
        return -1
    }

    let num: Int64 = rb.read(Array<Byte>(1024, item: 0))
    if(num != -1) {
        println(-2)
        return -2
    }


    var reader: InputStream = ByteArrayStream(10)
    let tr: TransportReader = TransportReader(reader: reader)
    if(tr.length != -1) {
        println(-1)
        return -1
    }

    let num2: Int64 = tr.read(Array<Byte>(1024, item: 0))
    if(num2 != -1) {
        println(-2)
        return -2
    }

    return 0
}