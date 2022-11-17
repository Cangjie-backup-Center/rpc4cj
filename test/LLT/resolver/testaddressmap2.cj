// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
from grpc import grpc.*
from grpc import resolver.*
from grpc import attributes.*
from grpc import resolver.manual.*

main() {
    var addr1 = Address()
    var addr2 = Address()
    addr1.addr = "123"
    addr1.addrType = 23
    addr1.attributes = attributes.new<Int64,String>(123,"asdas")
    addr2.addrType = 23
    addr2.attributes = attributes.new<Int64,String>(123,"asdas")
    addr2.addr = "123"
    if(!addr1.equal(addr2)) {
        return 1
    }
    addr2.attributes = attributes.new<Int64,String>(0,"")
    if(!addr1.equal(addr2)) {
        return 0
    }
    return 1
}