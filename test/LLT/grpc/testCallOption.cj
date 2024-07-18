// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import std.collection.*

main(): Int64 {
    var cpos = ArrayList<CallOption>()
    var cop1 = CallContentSubtype("123")
    var cop2 = failFast(true)
    var cop3 = maxCallSendMsgSize(43)
    var cop4 = maxRetryRPCBufferSize(123)
    var cop5 = useCompressor("nono")
    var cop6 = waitForReady(true)
    cpos.append(cop1)
    cpos.append(cop2)
    cpos.append(cop3)
    cpos.append(cop4)
    cpos.append(cop5)
    cpos.append(cop6)
    var callinfo = CallInfo()
    try {
        for (i in cpos) {
            i.before(callinfo)
        }
    } catch (e: Exception) {
        return 1
    }
    return 0
}
