// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import std.collection.*

main(): Int64 {
    var md: MetaData = MetaData()
    md["key"] = ArrayList<String>(["val"])
    try {
        md.delete("test")
    } catch (e: Exception) {
        println(e.message)
        return 0
    }
    return 1
}