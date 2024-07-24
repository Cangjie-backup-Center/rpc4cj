// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.util.*

main(): Int64 {
    var authinfo: CommonAuthInfo = CommonAuthInfo()
    var info = Info(authinfo.getCommonAuthInfo())
    if (info.authType() == "insecure") {
        return 0
    }
    return 1
}
