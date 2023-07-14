// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import http2.frame.*
from rpc4cj import util.*
from std import collection.*

main (){

    let str: String = "abc"

    var si: String = clearHeadAndTailControlCharacters(str)
    if (!si.equals(str)) {
        println(-1)
        return -1
    }
    return 0
}