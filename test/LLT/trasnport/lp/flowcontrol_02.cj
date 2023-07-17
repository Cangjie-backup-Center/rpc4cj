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
    iw.onRead(10)

    let iw2: InFlow = InFlow()
    iw2.onData(16)
    iw2.onRead(10)

    let iw3: InFlow = InFlow()
    iw3.onData(16)
    iw3.onRead(0)

    let iw4: InFlow = InFlow()
    iw4.newLimit(1000)
    iw4.onData(16)
    iw4.onRead(0)

    return 0
}