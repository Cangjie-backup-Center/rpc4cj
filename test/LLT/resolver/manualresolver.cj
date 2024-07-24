// EXEC: cjc %import-path %L %l %f   %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.grpc.*
public import rpc4cj.resolver.*
public import rpc4cj.resolver.manual.*
public import std.sync.*
public import std.time.*

public import std.collection.*

internal import rpc4cj.resolver.State as resolverState

foreign func htons(port: UInt16): UInt16
public func portTrans(port: UInt16): UInt16 {
    unsafe { htons(port) }
}

var port: UInt16 = 0
main() {
    let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
	ss.bind()
	port = portTrans(ss.localAddress.port)
    spawn{ =>
        let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))
        let server: Server = Server()
        server.serve(lis)
    }
    sleep(Duration.second * 3)

    var r = newBuilderWithScheme("test")
    var list = ArrayList<Address>()
    var addr1 = Address()
    addr1.addr = "127.0.0.1:${port}"
    list.append(addr1)
    var s = resolverState(address: list)
    r.initialState(s)
    var dialOption =  ArrayList<DialOption>()
    dialOption.append(withResolvers(r))
    try {
        dial("test:///dasdgha", dialOption)
        r.close()
    } catch (e: Exception) {
        println(e)
        return 1
    }
    return 0
}