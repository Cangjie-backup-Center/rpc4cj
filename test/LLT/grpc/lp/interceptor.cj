// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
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