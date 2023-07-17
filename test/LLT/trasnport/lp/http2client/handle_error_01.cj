// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*

from rpc4cj import http2.hpack.*
from rpc4cj import http2.http.*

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