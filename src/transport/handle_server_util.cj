/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package rpc4cj.transport

/*
 * The non-zero error is returned to the corresponding error value, which is expected by the caller of grpc.parser.recvMsg.
 *  In particular, in can only be:
 *    - io.EOF
 *    - io.ErrUnexpectedEOF
 *    - of type transport.ConnectionError
 *    - an error from the status package
 */
public func mapRecvMsgError(err: GrpcError): GrpcError {
    let flagEOF: Bool = err is EOFError
    let flagUEOF: Bool = err is ErrUnexpectedEOF
    if (flagEOF || flagUEOF) {
        return err
    }
    let flagSError: Bool = err is StreamError
    if (flagSError) {
        if (err.code >= ErrCodeNo && err.code <= ErrCodeHTTP11Required) {
            let code: UInt32 = http2ErrConvTab[Int64(err.code)]
            return GrpcError(code, err.msg)
        }
    }
    if (err.msg.contains("body closed by handler")) {
        return GrpcError(Canceled, err.getError())
    }
    return ConnectionError(err.msg, true, err)
}

let grpcMissingPort: String   = "missing port in address"
let grpcTooManyColons: String = "too many colons in address"

public func splitHostPort(strHostPort: String): (String, String, String) {
    var j: Int64 = 0
    var k: Int64 = 0
    var host: String = ""
    //schema://host[:port#]/path/.../[?query-string][#anchor]
    let lastColonIndex: Int64 = strHostPort.lastIndexOf(":") ?? -1
    if (lastColonIndex < 0) {
        return (strHostPort, "", grpcMissingPort)
    }

    if (UInt32(strHostPort[0]) == UInt32(r'[')) {
        // The first "]" should precede the last ":"
        let end: Int64 = strHostPort.indexOf("]") ?? -1
        if (end < 0) {
            return (strHostPort, "", "missing ']' in address")
        }

        let colonNum: Int64 = end + 1
        if (colonNum != lastColonIndex && colonNum == strHostPort.size) {
            return (strHostPort, "", grpcMissingPort)
        } else if (colonNum != lastColonIndex && UInt32(strHostPort[end + 1]) == UInt32(r':')) {
            // "]" is not followed by the last colon.
            return (strHostPort, "", grpcTooManyColons)
        } else if (colonNum != lastColonIndex) {
            // ']' is not followed by a colon
            return (strHostPort, "", grpcMissingPort)
        }
        host = strHostPort[1..end]
        j = 1
        k = end + 1
    } else {
        host = strHostPort[0..lastColonIndex]
        if ((host.indexOf(":") ?? -1) >= 0) {
            return (strHostPort, "", grpcTooManyColons)
        }
    }
    let num: Int64 = strHostPort.size
    if ((strHostPort[j..num].indexOf("[") ?? -1) >= 0) {
        return (strHostPort, "", "unexpected '[' in address")
    }
    if ((strHostPort[k..num].indexOf("]") ?? -1) >= 0) {
        return (strHostPort, "", "unexpected ']' in address")
    }
    return (host, strHostPort[lastColonIndex + 1..num], "")
}
