// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*
public import std.collection.*

main (){
    var md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    var mds: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    mds.put("test1",["123"])
    md.put("test1",["456"])
    md.put("test2",["789"])
    join(mds, md)
    if (!mds.contains("test2")) {
        return 1
    }
    if (mds.get("test1").getOrThrow().size < 2) {
        return 1
    }
    return 0
}