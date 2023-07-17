// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import http2.hpack.*
from rpc4cj import http2.frame.*
from rpc4cj import util.*
from std import collection.*

main (){

    var map: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    map.put(":status", Array<String>(["0"]))
    map.put("xiaoli", Array<String>(["0", "abc", "666"]))
    appendHeaderFieldsFromMD(Array<HeaderField>(), map)

    return 0
}