// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import util.*

main(): Int64 {
    var authinfo: CommonAuthInfo = CommonAuthInfo()
    var info = Info(authinfo.getCommonAuthInfo())
    if (info.authType() == "insecure") {
        return 0
    }
    return 1
}
