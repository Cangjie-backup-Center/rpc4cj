// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*

from std import socket.*
from std import io.*

var port: UInt16 = 0
main (){

    let frame: Frame = Frame(10, 20, 0, 1)
    let str: String = frame.toString()
    if (!str.contains("length = 10")) {
        println(-1)
        return -1
    }

    println("end")

    return 0
}