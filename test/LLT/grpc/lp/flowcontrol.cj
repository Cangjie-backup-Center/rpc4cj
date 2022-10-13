// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*

main (){
    let wq: WriteQuota = WriteQuota(10)

    if (wq.isNull()) {
        return -1
    }
    
    return 0
}
