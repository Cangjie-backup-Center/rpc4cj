// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from std import collection.*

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