// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*

main (){
    let handler: FuncServerOption = FuncServerOption(defaultFuncServerOption)
    handler.apply(ServerOptions())

    return 0
}

public func defaultFuncServerOption(_: ServerOptions): Unit {}
