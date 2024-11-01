/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

package rpc4cj.transport

internal import std.convert.*

/*
 * It is an implementation of ServerTransport.
 * It only replies to one gRPC request (one HTTP request) using the net/HTTP handler interface.
 * At this point, the http handler guarantees to speak through http/2, so it can speak a valid gRPC.
 */
public class ServerHandlerTransport <: ServerTransport {

    protected var rw: ResponseWriteStream = EmptyResponseWriteStream()
    //protected var req: HttpRequest = HttpRequest(RequestMethod.GET, "")
    protected var req: HttpRequest = HttpRequestBuilder().version(HTTP2_0).method("GET").build()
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
                //req!: HttpRequest = HttpRequest(RequestMethod.GET, ""),
                req!: HttpRequest = HttpRequestBuilder().version(HTTP2_0).method("GET").build(),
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
    public static func newServerHandlerTransport(w: ResponseWriteStream, r: HttpRequest, stats: Array<GrpcHandler>): (ServerTransport, GrpcError){
        if (r.version != HTTP2_0) {
            return (ServerHandlerTransport(isNone: true), GrpcError(GrpcUnknown, "gRPC requires HTTP/2"))
        }
        if (r.method != "POST") {
            return (ServerHandlerTransport(isNone: true), GrpcError(GrpcUnknown, "invalid gRPC request method"))
        }
        let cTypeArr: ArrayList<String> = collectArrayList<String>(r.headers.get("Content-Type"))
        let cType: String = cTypeArr.get(0) ?? ""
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
        //let v: String = r.header.get("grpc-timeout") ?? ""
        let v: String = collectArrayList<String>(r.headers.get("grpc-timeout")).get(0) ?? ""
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
        if (!r.url.hostName.isEmpty()) {
            appendHashMapValue(metakv, ":authority", r.url.hostName+":"+r.url.port)
        }
        for ((kk, vv) in r.headers) {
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

    public func handleStreams(startStream: (Stream) -> Unit, _: (String) -> Unit): Unit {
        let req: HttpRequest = this.req
        //var strEncoding: String = req.header.get("grpc-encoding") ?? ""
        var strEncoding: String = collectArrayList<String>(req.headers.get("grpc-encoding")).get(0) ?? ""
        if (strEncoding.isEmpty()) {
            //strEncoding = req.header.get("Grpc-Encoding") ?? ""
            strEncoding = collectArrayList<String>(req.headers.get("Grpc-Encoding")).get(0) ?? ""
        }
        let s: Stream = Stream(
            ctx:            context(),
            id:             0,
            method:         req.url.path,
            st:             this,
            recvCompress:   strEncoding,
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
            var buf: Array<UInt8> = Array<UInt8>(readSize, repeat: 0)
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
                    buf = Array<UInt8>(readSize, repeat: 0)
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
            let header: HttpHeaders= this.rw.header()
            header.set("Grpc-Status", st.code.toString())
            let msg: String = st.msg
            if (!msg.isEmpty()) {
                header.set("Grpc-MessageLite", encodeGrpcMessage(msg))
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
                        //header.add(trailerPrefix + k, encodeMetadataHeader(k, vv[i]))
                        header.add(k, encodeMetadataHeader(k, vv[i]))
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
            data = BaseCodec().marshal((errMessage as MessageLite).getOrThrow())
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
        let header: HttpHeaders = this.rw.header()
        header.set("Date", "")
        header.set("Content-Type", this.contentType)

        header.add("Trailer", "Grpc-Status")
        header.add("Trailer", "Grpc-MessageLite")
        header.add("Trailer", "Grpc-Status-Details-Bin")

        if (!stream.sendCompress.isEmpty()) {
            header.set("Grpc-Encoding", stream.sendCompress)
        }
    }

    //Set the public header on the first write call (write, WriteHeader, or WriteStatus).
    public func writeCustomHeaders(stream: Stream): Unit {
        let header: HttpHeaders = this.rw.header()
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
        let remoteAddr: String = this.req.url.hostName+":"+this.req.url.port
        if (this.req.url.hostName.isEmpty()) {
            return IPSocketAddress("0.0.0.0", 0)
        }
        let (host, port, err): (String, String, String) = splitHostPort(remoteAddr)
        if(!err.isEmpty()){
            return IPSocketAddress("0.0.0.0", 0)
        }
        return IPSocketAddress(host, UInt16.parse(port))
    }

    public func incrMsgSent(): Unit {}

    public func incrMsgRecv(): Unit {}

    public func drain(): Unit {
        throw Exception("drain() is not implemented")
    }

    public func context(): Context {
        return valueCtx(emptyCtx(), "header", this.headerMD)
    }

}


public interface ResponseWriteStream <: OutputStream {
    func header(): HttpHeaders

    func write(buf: Array<UInt8>): Unit

    func writeStatusCode(statusCode: Int64): Unit
}

public class EmptyResponseWriteStream <: ResponseWriteStream {
    public func header(): HttpHeaders{ return HttpHeaders() }
    public func write(buf: Array<UInt8>): Unit {buf}
    public func writeStatusCode(statusCode: Int64): Unit {statusCode}
    public func flush(): Unit {}
}