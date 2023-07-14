// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import resolver.*
from rpc4cj import resolver.manual.*

main() {
    var addrmap = newAddressMap()
    var addr = Address()
    addr.addr = "122"
    addr.addrType = 23
    addrmap.set(addr, "test")
    var (a,b) = addrmap.get(addr)
    if (addrmap.len() == 1 && addrmap.keys().size == 1) {
        addrmap.delete(addr)
    }
    try {
        addrmap.delete(addr)
    } catch(e: NoneValueException) {
        return 0
    }
    return 1
}