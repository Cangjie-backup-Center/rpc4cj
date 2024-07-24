// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*

main (){
    var n: UInt8 = 8
    if (parseUInt8ToHexadecimal(n) != "%08") {
        return 1
    }
    if (encodeGrpcMessage("test") != "test") {
        return 1
    }
    if (encodeGrpcMessageUnchecked("test2") != "test2") {
        return 1
    }
    return 0
}