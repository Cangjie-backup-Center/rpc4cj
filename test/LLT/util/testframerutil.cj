// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import util.*
from std import collection.*

main (){
    var arr: Array<Byte> = [1,2,1,8]
    var num: UInt32 = 16908552
    var buf = ArrayList<Byte>()
    putUInt32(buf, num)
    if (buf.toString() != "[1, 2, 1, 8]"){
        return 1
    }
    var num1 = getUInt32(arr)
    if (num1 != num) {
        return 1
    }
    return 0
}