// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*


main (){
    let iw: IncomingWindowUpdate = IncomingWindowUpdate()
    var flag: Bool = iw.isTransportResponseFrame()
    if(flag) {
        println(-1)
        return -1
    }

    let os: OutgoingSettings = OutgoingSettings()
    flag = os.isTransportResponseFrame()
    if(flag) {
        println(-2)
        return -2
    }

    let ia: IncomingGoAway = IncomingGoAway()
    flag = ia.isTransportResponseFrame()
    if(flag) {
        println(-3)
        return -3
    }

    let ga: GoAway = GoAway()
    flag = ga.isTransportResponseFrame()
    if(flag) {
        println(-4)
        return -4
    }

    let cs: CleanupStream = CleanupStream()
    flag = cs.isTransportResponseFrame()
    if(flag) {
        println(-5)
        return -5
    }

    let eas: EarlyAbortStream = EarlyAbortStream()
    flag = eas.isTransportResponseFrame()
    if(flag) {
        println(-6)
        return -6
    }


    return 0
}