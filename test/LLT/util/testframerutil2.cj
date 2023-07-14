// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import util.*
from std import collection.*

main (){
    var arr: Array<Byte> = [1,2,1,8]
    var num: UInt16 = 12123
    var num2: UInt32 = 1546324
    var buf = ArrayList<Byte>()
    var arraybuf = Array<Byte>(4, item:0)
    putUInt16(arraybuf, num, 0)
    if (arraybuf.toString() != "[47, 91, 0, 0]"){
        return 1
    }
    putByte3(arraybuf, num2, 0)
    if (arraybuf.toString() != "[23, 152, 84, 0]"){
        return 1
    }
    putUInt32(arraybuf, num2, 0)
    if (arraybuf.toString() != "[0, 23, 152, 84]"){
        return 1
    }
    putByteArray(arraybuf, arr, 0)
    if (arraybuf.toString() != "[1, 2, 1, 8]"){
        return 1
    }
    if (isReservedHeader("content-type")) {
        return 0
    }
    return 1
}