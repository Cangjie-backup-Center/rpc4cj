// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*

main (){
    let si: ServerInHandle = ServerInHandle(defaultSE)

    if (si.isNull()) {
        return -1
    }
    
    return 0
}

func defaultSE(str: String): GrpcError {
    return GrpcError()
}