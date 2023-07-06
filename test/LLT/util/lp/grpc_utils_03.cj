// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import http2.hpack.*
from grpc import http2.frame.*
from grpc import util.*
from std import collection.*

main (){

    var map: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    map.put(":status", Array<String>(["0"]))
    map.put("xiaoli", Array<String>(["0", "abc", "666"]))
    appendHeaderFieldsFromMD(Array<HeaderField>(), map)

    return 0
}