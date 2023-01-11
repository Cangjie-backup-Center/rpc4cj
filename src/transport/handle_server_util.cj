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
