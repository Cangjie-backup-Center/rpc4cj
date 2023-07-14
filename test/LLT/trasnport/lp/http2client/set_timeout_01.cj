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

    try {
        setGrpcTimeout(-1)
    } catch (e: Exception) {
        e.printStackTrace()
        return 0
    }

    println("end")

    return -1
}