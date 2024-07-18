// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import protobuf.*

main (){
    let st: ServerTransport = ServerHandlerTransport()
    let ss: ServerStream = ServerStream(stss: st)
    var md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    var err: GrpcError = ss.setHeader(md)
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    md.put("!xiaoli", Array<String>(["666"]))
    err = ss.setHeader(md)
    if (err.isNull()) {
        println(-2)
        return -2
    }

    md.clear()
    md.put("xiaoli", Array<String>(["666"]))

    err = ss.setHeader(md)
    if (!err.isNull()) {
        println(-3)
        return -3
    }

    return 0
}