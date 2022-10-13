// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from protobuf import protobuf.*

main (){
    let st: ServerTransport = ServerHandlerTransport()
    let ss: ServerStream = ServerStream(stss: st)
    var md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    var err: GrpcError = ss.setHeader(md)
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    md.put("!xiaoli", Array<String>(["666"]))
    err = ss.setHeader(md)
    if (err.isNull()) {
        println(-2)
        return -2
    }

    md.clear()
    md.put("xiaoli", Array<String>(["666"]))

    err = ss.setHeader(md)
    if (!err.isNull()) {
        println(-3)
        return -3
    }

    return 0
}