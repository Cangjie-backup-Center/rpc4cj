// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.http2.frame.*
public import rpc4cj.util.*
public import std.collection.*

main (){
    let ss: String = "application/grpc"
    let (_, flag): (String, Bool) = handleContentSubtype(ss)
    if (!flag) {
        println(-1)
        return -1
    }

    let ss2: String = "application/grpc+;"
    let (_, flag2): (String, Bool) = handleContentSubtype(ss2)
    if (!flag2) {
        println(-2)
        return -2
    }

    let ss3: String = "application/grpc!"
    let (_, flag3): (String, Bool) = handleContentSubtype(ss3)
    if (flag3) {
        println(-3)
        return -3
    }

    return 0
}