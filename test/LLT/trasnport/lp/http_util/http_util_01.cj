// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.time.*


main (){
    let (_, flag): (Duration, Bool) = timeoutUnitToDuration(r'H')
    if(!flag) {
        println(-1)
        return -1
    }

    let (_, flag2): (Duration, Bool) = timeoutUnitToDuration(r'M')
    if(!flag2) {
        println(-2)
        return -2
    }

    let (_, flag3): (Duration, Bool) = timeoutUnitToDuration(r'S')
    if(!flag3) {
        println(-3)
        return -3
    }

    let (_, flag4): (Duration, Bool) = timeoutUnitToDuration(r'm')
    if(!flag4) {
        println(-4)
        return -4
    }

    let (_, flag5): (Duration, Bool) = timeoutUnitToDuration(r'u')
    if(!flag5) {
        println(-5)
        return -5
    }

    let (_, flag6): (Duration, Bool) = timeoutUnitToDuration(r'n')
    if(!flag6) {
        println(-6)
        return -6
    }

    let (_, flag7): (Duration, Bool) = timeoutUnitToDuration(r'x')
    if(flag7) {
        println(-7)
        return -7
    }

    return 0
}