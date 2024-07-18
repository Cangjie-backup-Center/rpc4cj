// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.http2.frame.*
public import rpc4cj.util.*
public import std.collection.*

main (){

    let str: String = "abc"

    var si: String = clearHeadAndTailControlCharacters(str)
    if (si != str) {
        println(-1)
        return -1
    }
    return 0
}