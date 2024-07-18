// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import std.collection.*

main(): Int64 {
    var md: MetaData = MetaData()
    md.set("TEST1",ArrayList<String>(["111"]))
    md.append("TEST1",ArrayList<String>(["222","adqwwqew"]))
    if (md["TEST1"].size != 3){
        return 1
    }
    md.set("TEST1",ArrayList<String>(["QWE"]))
    if (md["TEST1"].size != 1){
        return 1
    }
    return 0
}