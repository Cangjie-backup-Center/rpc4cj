// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*

from http2 import hpack.*
from http2 import http.*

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