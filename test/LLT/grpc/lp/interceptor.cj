// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*

main (){
    let usi: UnaryServerInfo = UnaryServerInfo(server: 0)
    if(!usi.fullMethod.isEmpty()) {
        return -1
    }

    let ssi: StreamServerInfo = StreamServerInfo()
    if(!ssi.fullMethod.isEmpty()) {
        return -2
    }
    if(ssi.isClientStream) {
        return -3
    }
    if(ssi.isServerStream) {
        return -4
    }


    return 0
}