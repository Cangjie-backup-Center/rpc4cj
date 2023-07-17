// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*

main (){
    let cti: ConnTagInfo = ConnTagInfo()
    let ti: RPCTagInfo = RPCTagInfo()
    if(!ti.fullMethodName.isEmpty()) {
        return -1
    }
    if(ti.failFast) {
        return -2
    }

    return 0
}