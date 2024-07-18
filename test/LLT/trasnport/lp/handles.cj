// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*

main (){
    ConnTagInfo()
    let ti: RPCTagInfo = RPCTagInfo()
    if(!ti.fullMethodName.isEmpty()) {
        return -1
    }
    if(ti.failFast) {
        return -2
    }

    return 0
}