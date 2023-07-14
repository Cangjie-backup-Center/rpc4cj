// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*

main (){
    let usi: UnaryServerInfo = UnaryServerInfo(server: 0)
    if(!usi.fullMethod.isEmpty()) {
        return -1
    }

    let ssi: StreamServerInfo = StreamServerInfo()
    if(!ssi.fullMethod.isEmpty()) {
        return -2
    }
    if(ssi.isClientStream) {
        return -3
    }
    if(ssi.isServerStream) {
        return -4
    }


    return 0
}