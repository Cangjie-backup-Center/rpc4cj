// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.resolver.*
public import rpc4cj.resolver.manual.*

main() {
    var addrmap = newAddressMap()
    var addr = Address()
    addr.addr = "122"
    addr.addrType = 23
    addrmap.set(addr, "test")
    addrmap.set(addr, "test2")
    var (_,_) = addrmap.get(addr)
    
    if (addrmap.len() == 1 && addrmap.keys().size == 1) {
        addrmap.delete(addr)
        if (addrmap.len() == 0) {
            return 0
        }
    }
    return 1
}