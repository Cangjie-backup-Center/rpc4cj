// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import std.collection.*

main(): Int64 {
    var md: MetaData = MetaData()
    md["key"] = ArrayList<String>(["val"])
    var md2 = md.copy()
    if (md["key"] != md2["key"]) {
        return 1
    }
    return 0
}