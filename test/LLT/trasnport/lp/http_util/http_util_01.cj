// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import time.*


main (){
    let (time, flag): (Duration, Bool) = timeoutUnitToDuration('H')
    if(!flag) {
        println(-1)
        return -1
    }

    let (time2, flag2): (Duration, Bool) = timeoutUnitToDuration('M')
    if(!flag2) {
        println(-2)
        return -2
    }

    let (time3, flag3): (Duration, Bool) = timeoutUnitToDuration('S')
    if(!flag3) {
        println(-3)
        return -3
    }

    let (time4, flag4): (Duration, Bool) = timeoutUnitToDuration('m')
    if(!flag4) {
        println(-4)
        return -4
    }

    let (time5, flag5): (Duration, Bool) = timeoutUnitToDuration('u')
    if(!flag5) {
        println(-5)
        return -5
    }

    let (time6, flag6): (Duration, Bool) = timeoutUnitToDuration('n')
    if(!flag6) {
        println(-6)
        return -6
    }

    let (time7, flag7): (Duration, Bool) = timeoutUnitToDuration('x')
    if(flag7) {
        println(-7)
        return -7
    }

    return 0
}