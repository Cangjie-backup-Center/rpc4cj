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

    try {
        md.put("!xiaoli", Array<String>(["666"]))
        let err: GrpcError = ss.sendHeader(md)
        if (err.isNull()) {
            return -1
        }

        md.clear()
        md.put("xiaoli", Array<String>(["666"]))
        ss.sendHeader(md)

    } catch(e: Exception) {
        println("不进行实际发送")
        return 0
    }

    return 0
}