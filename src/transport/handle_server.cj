
package transport


/*
 * It is an implementation of ServerTransport.
 * It only replies to one gRPC request (one HTTP request) using the net/HTTP handler interface.
 * At this point, the http handler guarantees to speak through http/2, so it can speak a valid gRPC.
 */
public class ServerHandlerTransport <: ServerTransport {

    protected var rw: ResponseWriteStream = EmptyResponseWriteStream()
    protected var req: Request = Request(RequestMethod.GET, "")
    protected var timeoutSet: Bool = false
    protected var timeout: Duration = EMPTY_TIME

    protected var headerMD: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    protected let writeStatusMu: ReentrantMutex = ReentrantMutex()

    //Only the image request content type
    protected var contentType: String = ""

    /*
     * We store contentType and contentSubtype at the same time, so we won't continue to recreate them.
     * Make sure you are in the handler_ Server and http2_ Keep consistency between servers.
     */
    protected var contentSubtype: String = ""

    protected var stats: Array<GrpcHandler> = Array<GrpcHandler>()

    protected var isNone: Bool = false

    public init(rw!: ResponseWriteStream = EmptyResponseWriteStream(),
                req!: Request = Request(RequestMethod.GET, ""),
                contentType!: String = "",
                contentSubtype!: String = "",
                stats!: Array<GrpcHandler> = Array<GrpcHandler>(),
                isNone!: Bool = false) {
        this.rw = rw
        this.req = req
        this.contentType = contentType
        this.contentSubtype = contentSubtype
        this.stats = stats
        this.isNone = isNone
    }

    public func isNull(): Bool {
        return this.isNone
    }

    /*
     * Returns the ServerTransport that handles gRPC from within the http handler.
     * It requires the http server to support http/2.
     */
    public static func newServerHandlerTransport(w: ResponseWriteStream, r: Request, stats: Array<GrpcHandler>): (ServerTransport, GrpcError){
        if (r.protoMajor != 2) {
            return (ServerHandlerTransport(isNone: true), GrpcError(GrpcUnknown, "gRPC requires HTTP/2"))
        }
        if (r.method != RequestMethod.POST) {
            return (ServerHandlerTransport(isNone: true), GrpcError(GrpcUnknown, "invalid gRPC request method"))
        }
        let cType: String = r.header.get("Content-Type") ?? ""
        let (cstype, validContentType): (String, Bool) = handleContentSubtype(cType)
        if (!validContentType) {
            return (ServerHandlerTransport(isNone: true), GrpcError(GrpcUnknown, "invalid gRPC request content-type"))
        }
        let st: ServerHandlerTransport = ServerHandlerTransport(
            rw:             w,
            req:            r,
            contentType:    cType,
            contentSubtype: cstype,
            stats:          stats
        )
        let v: String = r.header.get("grpc-timeout") ?? ""
        if (!v.isEmpty()) {
            let (to, err): (Duration, GrpcError)= decodeTimeout(v)
            if (!err.isNull()) {
                let msg: String = "malformed time-out: " + err.msg
                return (ServerHandlerTransport(isNone: true), GrpcError(insideInternal, msg))
            }
            st.timeoutSet = true
            st.timeout = to
        }
        var metakv: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
        metakv.put("content-type", [cType])
        if (!r.host.isEmpty()) {
            appendHashMapValue(metakv, ":authority", r.host)
        }
        for ((kk, vv) in r.header) {
            let k: String = kk.toAsciiLower()
            if (isReservedHeader(k) && !isWhitelistedHeader(k)) {
                continue
            }
            for (vin in vv) {
                let (val, err): (String, GrpcError)= decodeMetadataHeader(k, vin)
                if (!err.isNull()) {
                    return (ServerHandlerTransport(isNone: true), GrpcError(insideInternal, "malformed binary metadata: ${err.msg}"))
                }
                appendHashMapValue(metakv, k, val)
            }
        }
        st.headerMD = metakv
        return (st, NULL_ERR)
    }

    public func handleStreams(startStream: (Stream) -> Unit, traceCtx: (String) -> Unit): Unit {
        let req: Request = this.req
        let s: Stream = Stream(
            id:             0,
            method:         req.url.path,
            st:             this,
            recvCompress:   req.header.get("grpc-encoding") ?? "",
            contentSubtype: this.contentSubtype
        )

        let num: Int64 = this.stats.size
        for (i in 0..num) {
            let sh: GrpcHandler = this.stats[i]
            sh.tagRPC(RPCTagInfo(fullMethodName: s.method))
            let inHeader: InHeader = InHeader(
                fullMethod:  s.method,
                remoteAddr:  this.getRemoteAddr(),
                compression: s.recvCompress
            )
            sh.handleRPC(inHeader)
        }

        let reader: InputStream = RecvBufferReader(recv: s.buf)
        s.trReader = TransportReader(reader: reader)
        spawn { =>
            let readSize: Int64 = 8196
            var buf: Array<UInt8> = Array<UInt8>(readSize, item: 0)
            while (true) {
                var err: GrpcError = NULL_ERR
                var n: Int64 = 0
                try {
                    n = req.body.read(buf)
                } catch (e: Exception) {
                    err = GrpcError(GrpcUnknown, e.message)
                }
                if (n > 0) {
                    s.write(buf[0..n])
                    buf = buf[n..buf.size]
                } else if (n == 0) {
                    s.buf.put(RecvMsg(err: EOF_ERR))
                    return
                }
                if (!err.isNull()) {
                    s.buf.put(RecvMsg(err: mapRecvMsgError(err)))
                    return
                }
                if (buf.size == 0) {
                    buf = Array<UInt8>(readSize, item: 0)
                }
            }
        }
        startStream(s)
    }

    public func writeHeader(s: Stream, md: HashMap<String, Array<String>>): GrpcError {
        let err: GrpcError = s.setHeader(md)
        if (!err.isNull()) {
            return err
        }
    
        let headersWritten: Bool = s.updateHeaderSent()
        if (!headersWritten) {
            this.writePendingHeaders(s)
        }
        this.rw.writeStatusCode(200)
        this.rw.flush()
    
        if (err.isNull()) {
            let num: Int64 = this.stats.size
            for (i in 0..num) {
                let sh: GrpcHandler = this.stats[i]
                sh.handleRPC(OutHeader(header: md.clone(), compression: s.sendCompress))
            }
        }
        return err
    }
    
    public func write(s: Stream, hdr: Array<UInt8>, data: Array<UInt8>): GrpcError {
        let headersWritten: Bool = s.updateHeaderSent()
        if (!headersWritten) {
            this.writePendingHeaders(s)
        }
        this.rw.write(hdr)
        this.rw.write(data)
        this.rw.flush()
        return NULL_ERR
    }

    public func writeStatus(s: Stream, st: GrpcError): GrpcError {
        synchronized(this.writeStatusMu) {
            let headersWritten: Bool = s.updateHeaderSent()
            var err: GrpcError = NULL_ERR
            if (!headersWritten) {
                this.writePendingHeaders(s)
            }
            this.rw.flush()
            let header: Header= this.rw.header()
            header.set("Grpc-Status", st.code.toString())
            let msg: String = st.msg
            if (!msg.isEmpty()) {
                header.set("Grpc-Message", encodeGrpcMessage(msg))
            }

            if (!st.isNull()) {
                let (stBytes, errh): (Array<UInt8>, GrpcError) = handleMarshal(st)
                if (!errh.isNull()) {
                    throw Exception(errh.msg)
                }
                header.set("Grpc-Status-Details-Bin", encodeBinHeader(stBytes))
            }

            let md: HashMap<String, Array<String>> = s.getTrailer()
            if (md.size > 0) {
                for ((k, vv) in md) {
                    if (isReservedHeader(k)) {
                        continue
                    }
                    let num: Int64 = vv.size
                    for (i in 0..num) {
                        header.add(trailerPrefix + k, encodeMetadataHeader(k, vv[i]))
                    }
                }
            }

            if (err.isNull()) {
                let num: Int64 = this.stats.size
                for (i in 0..num) {
                    let sh: GrpcHandler = this.stats[i]
                    sh.handleRPC(OutTrailer(trailer: s.trailer.clone()))
                }
            }
            this.close()
            return err
        }
    }

    public func handleMarshal(err: GrpcError): (Array<UInt8>, GrpcError) {
        var data: Array<Byte> = Array<Byte>()
        var error: GrpcError = NULL_ERR
        try {
            let errMessage: GrpcErrorMessage = GrpcErrorMessage(err.code, err.msg)
            data = BaseCodec().marshal((errMessage as Message).getOrThrow())
        } catch (e: Exception) {
            error = GrpcError(GrpcUnknown, e.message)
        }
        return (data, error)
    }

    //Set public and custom headers on the first write call (write, WriteHeader, or WriteStatus)
    public func writePendingHeaders(stream: Stream): Unit {
        this.writeCommonHeaders(stream)
        this.writeCustomHeaders(stream)
    }

    //Set the public header on the first write call (write, WriteHeader, or WriteStatus).
    public func writeCommonHeaders(stream: Stream): Unit {
        let header: Header = this.rw.header()
        header.set("Date", "")
        header.set("Content-Type", this.contentType)

        header.add("Trailer", "Grpc-Status")
        header.add("Trailer", "Grpc-Message")
        header.add("Trailer", "Grpc-Status-Details-Bin")

        if (!stream.sendCompress.isEmpty()) {
            header.set("Grpc-Encoding", stream.sendCompress)
        }
    }

    //Set the public header on the first write call (write, WriteHeader, or WriteStatus).
    public func writeCustomHeaders(stream: Stream): Unit {
        let header: Header = this.rw.header()
        let streamHeader: HashMap<String, Array<String>> = stream.header.clone()
        for ((k, vv) in streamHeader) {
            if (isReservedHeader(k)) {
                continue
            }
            let num: Int64 = vv.size
            for (i in 0..num) {
                header.add(k, encodeMetadataHeader(k, vv[i]))
            }
        }
        streamHeader.clear()
    }

    public func close(): Unit {}

    //like: “IP:port”
    public func getRemoteAddr(): SocketAddress {
        //let remoteAddr: String = this.req.remoteAddr
        let remoteAddr: String = this.req.url.host
        if (remoteAddr.isEmpty()) {
            return SocketAddress("0.0.0.0", 0)
        }
        let (host, port, err): (String, String, String) = splitHostPort(remoteAddr)
        if(!err.isEmpty()){
            return SocketAddress("0.0.0.0", 0)
        }
        return SocketAddress(host, UInt16.parse(port))
    }

    public func incrMsgSent(): Unit {}

    public func incrMsgRecv(): Unit {}

    public func drain(): Unit {
        throw Exception("drain() is not implemented")
    }

}

let missingPort: String   = "missing port in address"
let tooManyColons: String = "too many colons in address"

func splitHostPort(hostport: String): (String, String, String) {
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
        if ((hostport.indexOf(':') ?? -1) >= 0) {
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
