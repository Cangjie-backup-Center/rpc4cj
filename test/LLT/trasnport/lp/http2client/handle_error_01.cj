// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*

from grpc import http2.hpack.*
from grpc import http2.http.*

main (){

    let decode: Decoder = Decoder.newDecode()
    let resp: H2Response = H2Response(decode)

    let h2c: Http2Client = Http2Client()

    try {
        h2c.handleError("a100")
    } catch (e: Exception) {
        println("测试异常！")
        return 0
    }

    println("end")

    return -1
}