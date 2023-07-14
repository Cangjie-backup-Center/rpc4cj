// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import http2.frame.*
from rpc4cj import util.*
from std import collection.*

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