package transport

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

let missingPort: String   = "missing port in address"
let tooManyColons: String = "too many colons in address"

public func splitHostPort(hostport: String): (String, String, String) {
    var j: Int64 = 0
    var k: Int64 = 0
    var host: String = ""
    var port: String = ""

    //schema://host[:port#]/path/.../[?query-string][#anchor]
    let lastColonIndex: Int64 = hostport.lastIndexOf(':') ?? -1
    if (lastColonIndex < 0) {
        return (hostport, "", missingPort)
    }

    if (hostport[0] == '[') {
        // The first "]" should precede the last ":"
        let end: Int64 = hostport.indexOf(']') ?? -1
        if (end < 0) {
            return (hostport, "", "missing ']' in address")
        }

        let colonNum: Int64 = end + 1
        if (colonNum != lastColonIndex && colonNum == hostport.size) {
            return (hostport, "", missingPort)
        } else if (colonNum != lastColonIndex && hostport[end + 1] == ':') {
            // "]" is not followed by the last colon.
            return (hostport, "", tooManyColons)
        } else if (colonNum != lastColonIndex) {
            // ']' is not followed by a colon
            return (hostport, "", missingPort)
        }
        host = hostport[1..end]
        j = 1
        k = end + 1
    } else {
        host = hostport[0..lastColonIndex]
        if ((host.indexOf(':') ?? -1) >= 0) {
            return (hostport, "", tooManyColons)
        }
    }
    let num: Int64 = hostport.size
    if ((hostport[j..num].indexOf('[') ?? -1) >= 0) {
        return (hostport, "", "unexpected '[' in address")
    }
    if ((hostport[k..num].indexOf(']') ?? -1) >= 0) {
        return (hostport, "", "unexpected ']' in address")
    }
    return (host, hostport[lastColonIndex + 1..num], "")
}
