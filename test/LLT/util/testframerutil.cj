// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*
public import std.collection.*

main (){
    var arr: Array<Byte> = [1,2,1,8]
    var num: UInt32 = 16908552
    var buf = Array<Byte>(4, item: 0)
    putUInt32(buf, num, 0)
    if (buf.toString() != "[1, 2, 1, 8]"){
        return 1
    }
    var num1 = getUInt32(arr)
    if (num1 != num) {
        return 1
    }
    return 0
}