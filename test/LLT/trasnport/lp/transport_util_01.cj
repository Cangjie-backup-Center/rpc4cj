// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*


main (){
    let rb: RecvBufferReader = RecvBufferReader()
    println("rb.length = ${rb.length}")
    if(rb.length != -1) {
        println(-1)
        return -1
    }

    let num: Int64 = rb.read(Array<Byte>(1024, item: 0))
    println("num = ${num}")
    if(num != -1) {
        println(-2)
        return -2
    }


    var reader: InputStream = ByteArrayStream(10)
    let tr: TransportReader = TransportReader(reader: reader)
    println("tr.length = ${tr.length}")
    if(tr.length != -1) {
        println(-3)
        return -3
    }

    let num2: Int64 = tr.read(Array<Byte>(1024, item: 0))
    println("num2 = ${num2}")
    if(num2 != 0) {
        println(-4)
        return -4
    }

    return 0
}