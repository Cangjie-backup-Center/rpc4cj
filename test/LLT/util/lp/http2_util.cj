// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from http2 import frame.*
from grpc import util.*
from std import collection.*

main (){
    let ss: String = "application/grpc"
    let (str, flag): (String, Bool) = handleContentSubtype(ss)
    if (!flag) {
        println(-1)
        return -1
    }

    let ss2: String = "application/grpc+;"
    let (str2, flag2): (String, Bool) = handleContentSubtype(ss)
    if (!flag2) {
        println(-2)
        return -2
    }

    let ss3: String = "application/grpc!"
    let (str3, flag3): (String, Bool) = handleContentSubtype(ss)
    if (!flag3) {
        println(-3)
        return -3
    }

    var si: String = clearHeadAndTailControlCharacters(ss3)
    if (!si.equals(ss3)) {
        println(-4)
        return -4
    }

    let ss7: String = String.fromUtf8([30, 96, 97, 98])
    si = clearHeadAndTailControlCharacters(ss7)
    if (!ss7.contains(si)) {
        println(-7)
        return -7
    }

    var map: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    map.put("xiaoli", Array<String>(["0"]))
    appendHashMapValue(map, "xiaoli", "1")

    let frame: Http2Frame = Http2Frame(myflags: FLAG_PRIORITY)
    var bo: Bool = headersEnded(frame)
    if (bo) {
        println(-5)
        return -5
    }
    bo = hasPriority(frame)
    if (!bo) {
        println(-6)
        return -6
    }

    return 0
}