// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from std import collection.*

main() {
    var stream = Stream()
    var md = HashMap<String, Array<String>>()
    md.put("data1",["one"])
    md.put("data2",["two"])
    var err = stream.setTrailer(md)
    if (!err.isNull()) {
        return 1
    }
    var err2 = stream.setHeader(md)
    if (!err2.isNull()) {
        return 1
    }
    return 0
}