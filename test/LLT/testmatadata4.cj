from grpc import grpc.*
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