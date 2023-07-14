// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*

main (){
    let wq: WriteQuota = WriteQuota(10)

    if (wq.isNull()) {
        return -1
    }
    
    return 0
}
