// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.frame.*
public import rpc4cj.util.*
public import std.collection.*

main (){

    var map: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    map.put(":status", Array<String>(["0"]))
    map.put("xiaoli", Array<String>(["0", "abc", "666"]))
    appendHeaderFieldsFromMD(Array<HeaderField>(), map)

    return 0
}