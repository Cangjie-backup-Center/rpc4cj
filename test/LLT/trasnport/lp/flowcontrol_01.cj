// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*


main (){

    let iw: InFlow = InFlow()
    iw.onData(10)

    let iw2: InFlow = InFlow()
    iw2.newLimit(16)
    iw2.onData(10)

    return 0
}