// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import util.*
from std import collection.*

main(): Int64 {
    var nano = unixNano()
    if (!validStreamID(1)) {
        return 1
    }
    if (!validWireHeaderFieldName("asd")) {
        return 1
    }
    var (_,bool) = handleContentSubtype("")
    if (bool) {
        return 1
    }
    var map = HashMap<String, Array<String>>()
    appendHashMapValue(map,"test","12")
    if (map.size < 1) {
        return 1
    }
    return 0
}
