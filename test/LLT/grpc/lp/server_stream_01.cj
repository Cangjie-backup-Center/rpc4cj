// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from protobuf import protobuf.*

main (){
    let st: ServerTransport = ServerHandlerTransport()
    let ss: ServerStream = ServerStream(stss: st)
    var md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    try {
        md.put("!xiaoli", Array<String>(["666"]))
        let err: GrpcError = ss.sendHeader(md)
        if (err.isNull()) {
            return -1
        }

        md.clear()
        md.put("xiaoli", Array<String>(["666"]))
        ss.sendHeader(md)

    } catch(e: Exception) {
        println("不进行实际发送")
        return 0
    }

    return 0
}