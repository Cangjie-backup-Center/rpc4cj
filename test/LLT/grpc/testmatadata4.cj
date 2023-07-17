// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from std import collection.*

main(): Int64 {
    var md: MetaData = MetaData()
    md["key"] = ArrayList<String>(["val"])
    var md2 = md.copy()
    if (md["key"] != md2["key"]) {
        return 1
    }
    return 0
}