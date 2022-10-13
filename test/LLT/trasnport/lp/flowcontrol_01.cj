// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*


main (){

    let iw: InFlow = InFlow()
    iw.onData(10)

    let iw2: InFlow = InFlow()
    iw2.newLimit(16)
    iw2.onData(10)

    return 0
}