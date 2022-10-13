// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import util.*

main(): Int64 {
    var authinfo: CommonAuthInfo = CommonAuthInfo()
    var info = Info(authinfo.getCommonAuthInfo())
    if (info.authType() == "insecure") {
        return 0
    }
    return 1
}
