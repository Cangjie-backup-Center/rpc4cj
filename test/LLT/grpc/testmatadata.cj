// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from std import collection.*

main(): Int64 {
    var md: MetaData = MetaData()
    md.set("TEST1",ArrayList<String>(["111","asd"]))
    md.set("TEST2",ArrayList<String>(["222","adqwwqew"]))
    if (!md.get("TEST1")[0].toString().equals("111")){
        return 1
    }
    if (!md.get("TEST2")[1].toString().equals("adqwwqew")){
        return 1
    }
    return 0
}