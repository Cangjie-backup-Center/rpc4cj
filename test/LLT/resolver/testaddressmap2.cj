// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
from rpc4cj import grpc.*
from rpc4cj import resolver.*
from rpc4cj import attributes.*
from rpc4cj import resolver.manual.*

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