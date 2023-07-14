// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import util.*
from rpc4cj import http2.frame.*

main (){
    let (num, len): (Int32, Int64) = decodeRuneInString("")
    if (len > 0) {
        println(-1)
        return -1
    }

    let (num2, len2): (Int32, Int64) = decodeRuneInString("abc")
    if (len2 == 0) {
        println(-2)
        return -2
    }

    var str: String = String(Array<Char>(['Ü', '0', 'a']))
    let (num3, len3): (Int32, Int64) = decodeRuneInString(str)
    println("num3 = ${num3}, len3 = ${len3}")
    if (len3 == 0) {
        println(-3)
        return -3
    }

    var str2: String = String(Array<Char>(['Ü', '¶', 'Ü', 'Ü']))
    let (num4, len4): (Int32, Int64) = decodeRuneInString(str2)
    println("num4 = ${num4}, len4 = ${len4}")
    if (len4 == 0) {
        println(-4)
        return -4
    }

    var str5: String = String(Array<Char>(['á', '¶', 'Ü', 'Ü']))
    let (num5, len5): (Int32, Int64) = decodeRuneInString(str5)
    println("num5 = ${num5}, len5 = ${len5}")
    if (len5 == 0) {
        println(-5)
        return -5
    }

    var str6: String = String(Array<Char>(['á', '¶']))
    let (num6, len6): (Int32, Int64) = decodeRuneInString(str6)
    println("num6 = ${num6}, len6 = ${len6}")
    if (len6 == 0) {
        println(-6)
        return -6
    }

    var str7: String = String(Array<Char>(['á', '¶', '¶']))
    let (num7, len7): (Int32, Int64) = decodeRuneInString(str7)
    println("num7 = ${num7}, len7 = ${len7}")
    if (len7 == 0) {
        println(-7)
        return -7
    }

    return 0
}