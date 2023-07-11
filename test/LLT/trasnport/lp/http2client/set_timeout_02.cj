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

    try {
        setRefreshTime(-1)
    } catch (e: Exception) {
        e.printStackTrace()
        return 0
    }

    println("end")

    return -1
}