// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*


main (){
    let iw: OutStreamList = OutStreamList()
    iw.enqueue(OutStream(isNone: true))
    iw.dequeue()

    return 0
}