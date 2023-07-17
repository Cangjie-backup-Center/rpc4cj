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
    iw.newLimit(16)

    let iw1: InFlow = InFlow()
    iw1.maybeAdjust(2147483650)

    let iw2: InFlow = InFlow()
    iw2.newLimit(16)
    iw2.maybeAdjust(2)

    let iw3: InFlow = InFlow()
    iw3.newLimit(200)
    iw3.maybeAdjust(2147483646)

    return 0
}