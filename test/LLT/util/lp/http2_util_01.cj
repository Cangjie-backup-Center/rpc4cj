// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.http2.frame.*
public import rpc4cj.util.*
public import std.collection.*

main (){
    let ss: String = ""
    var flag: Bool = validWireHeaderFieldName(ss)
    if (flag) {
        println(-1)
        return -1
    }

    let ss2: String = "ABC123"
    flag = validWireHeaderFieldName(ss2)
    if (flag) {
        println(-2)
        return -2
    }

    let ss3: String = " :ABC123"
    flag = validWireHeaderFieldName(ss3)
    if (flag) {
        println(-3)
        return -3
    }

    return 0
}