// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*

main (){
    let handler: FuncServerOption = FuncServerOption(defaultFuncServerOption)
    handler.apply(ServerOptions())

    return 0
}

public func defaultFuncServerOption(so: ServerOptions): Unit {}
