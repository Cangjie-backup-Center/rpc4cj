// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.util.*
public import std.collection.*

main(): Int64 {
    unixNano()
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
