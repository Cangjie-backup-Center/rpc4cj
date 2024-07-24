// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import std.collection.*

main(): Int64 {
    var map = HashMap<String,ArrayList<String>>()
    map.put("key0",ArrayList<String>(["val0"]))
    var md: MetaData = MetaData(map)
    var (key, val) = DecodeKeyValue("key","val")
    var arr = ArrayList<String>()
    arr.append(key)
    arr.append(val)
    md.pairs(arr)
    if (md.len() != 2){
        return 1
    }
    md.delete("key")
    md.delete("key0")
    if (md.len() != 0){
        return 1
    }
    try {
        arr.append("123")
        md.pairs(arr)
    } catch (e: Exception){
        println(e)
        return 0
    }
    return 1
}