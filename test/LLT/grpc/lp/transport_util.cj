// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*

main (){
    let sc: ServerConfig = ServerConfig(
                    maxStreams            : 0,
                    connectionTimeout     : Duration.second,
                    inTapHandle           : ServerInHandle(),
                    statsHandlers         : ArrayList<GrpcHandler>(),
                    keepaliveParams       : ServerParameters(),
                    keepalivePolicy       : EnforcementPolicy(),
                    initialWindowSize     : 0,
                    initialConnWindowSize : 0,
                    writeBufferSize       : 0,
                    readBufferSize        : 0,
                    maxHeaderListSize     : 0,
                    headerTableSize       : 0)

    //let stream: Stream = Stream(true)
    let stream2: Stream = Stream(id: 0,
                                 method : "",
                                 recvCompress : "",
                                 st: None,
                                 fc: InFlow(),
                                 contentSubtype: "",
                                 isNone: false)

    let flag: Bool = stream2.isNull()
    if (flag) {
        return -1
    }

    println(stream2.length)

    var md: HashMap<String, Array<String>> = stream2.getTrailer()

    println(stream2.getStatus().getError())

    var err: GrpcError = stream2.setHeader(md)
    if (!err.isNull()) {
        return -2
    }
    err = stream2.setTrailer(md)
    if (!err.isNull()) {
        return -3
    }

    md.put("xiaoli", Array<String>())
    err = stream2.setHeader(md)
    if (!err.isNull()) {
        return -4
    }
    err = stream2.setTrailer(md)
    if (!err.isNull()) {
        return -5
    }

    try{
        stream2.sendHeader(md)
    } catch (e: Exception) {
        println("测试,底层conn并未产生实际的链接")
    }

    println(true)
    return 0
}