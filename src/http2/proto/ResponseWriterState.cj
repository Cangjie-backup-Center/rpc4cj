/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file handle the resquset and handle the response class.
 */

package http2.proto

from std import unicode.*
from std import fs.*
from net import http.*
import http2.utils.*
public struct PushOptions {
    public PushOptions(var method!: RequestMethod = GET, var header!: Header = Header()){}
}

/*
 * If the interface name is modified, please modify the pusherName variable of annotation at the same time
 * @see http2.annotation.pusherName
 */
public interface Http2Pusher <: ResponseWriteStream {
    func push(target: String, opts: PushOptions, isFile: Bool): Unit
}

let TRAILERPREFIX: String = "Trailer:"

class ResponseWriterState <: Http2Pusher {

    //Immutable within request:
    public let stream: H2ServerStream
    public var req: H2Request
    public var conn: H2ServerConn

    protected var body: ByteArrayStream = ByteArrayStream()

    /* Zero before call */
    public var handlerHeader: Header = Header()
    /* Snapshot of handlerheader when writing header */
    public var snapHeader: Header = Header()
    /* set in writeChunk */
    public var trailers: LinkedList<String> = LinkedList<String>()
    /* Status code passed to writeheader */
    public var status: Int64 = 200

    /* Writeheader called (explicit or implicit). Not necessarily sent to users. */
    public var wroteHeader: Bool = false
    /* have we sent the header frame? */
    public var sentHeader: Bool = false
    /* handler has finished */
    public var handlerDone: Bool = false

    /* Non zero if the handler sets the content length header */
    public var sentContentLen: Int64 = 0
    public var wroteBytes: Int64 = 0

    public init(stream: H2ServerStream, req: H2Request, conn: H2ServerConn) {
        this.stream = stream
        this.req = req
        this.conn = conn
    }

    /**
     *  +-----------------------------------------------+
     *  |                Length (24)                    |
     *  +---------------+---------------+---------------+
     *  |  0x5 (8)      | 0000 ??00 (8) |
     *  +-+-------------+---------------+-------------------------------+
     *  |R|                Stream Identifier (32)                       |
     *  +=+=============================================================+
     *  |Pad Length? (8)|
     *  +-+-------------+-----------------------------------------------+
     *  |R|                Promised Stream ID (31)                      |
     *  +-+-------------------------------------------------------------+
     *  |                  Header Block Fragment (*)                . . .
     *  +---------------------------------------------------------------+
     *  |                           Padding (*)                     . . .
     *  +---------------------------------------------------------------+
     *
     *  The server notifies the peer to initialize a new push stream to push data later:
     *  -The push stream is required to be in the open or half closed (remote) state, otherwise it will be reported to PROTOCOL_ ERROR Error:
     *  -The committed stream must not be used in the order in which it is opened, but only for later use
     *  -SETTINGS set by the receiving end_ ENABLE_ The PUSH flag determines whether to send, otherwise it is used as PROTOCOL_ ERROR
     *  -Once the receiver refuses to receive push, it will send RST_ STREAM frame informs the other party that the push is invalid
     *  Field list:
     *  -Promised Stream ID: 31 bits represent an unsigned natural number, which is a stream identifier reserved for push, and is subsequently applicable to sending push data
     *  -Header Block Fragment, the field value of the request header, which can be regarded as a resource request initiated by the server simulating the client
     *  Flag bit:
     *  END_ HEADERS (0x4/000000 10), this frame contains a complete header block, instead of being followed by CONTINUATION frame, PADDED (0x8/00000 100),
     *  The fill switch determines whether the following Pad Length and Padding should be filled, which is consistent with the HEADERS frame content, not to mention
     */
    public func push(target: String, opts: PushOptions, isFile: Bool): Unit {
        if (!this.conn.server.globalCfg.ishttp2) {
            this.conn.server.logger.error("The protocol is not a correct HTTP/2.0")
            return
        }
        if (this.conn.connCfg.ENABLE_PUSH == 0) {
            this.conn.server.logger.error("This client connection setting prohibits the use of service push.")
            return
        }
        if (this.stream.isPushed()) {
            this.conn.server.logger.error("http2: recursive push not allowed.")
            return
        }
        let HeaderFields: LinkedList<HeaderField> = LinkedList<HeaderField>()
        HeaderFields.append(HeaderField(":authority", req.url.hostName+":"+req.url.port, true))
        match (this.stream.sc.conn.sockClient) {
            case SocketC(v) => HeaderFields.append(HeaderField(":scheme", "http"))
            case TlsC(v)    => HeaderFields.append(HeaderField(":scheme", "https"))
        }
        match (opts.method) {
            case GET    => HeaderFields.append(HeaderField(":method", "GET"))
            case HEAD   => HeaderFields.append(HeaderField(":method", "HEAD", true))
            case _      =>
                this.conn.server.logger.error("The RFC effectively limits promised requests to GET and HEAD")
                return
        }
        let path = fs.Path(target)

        try {
            if (path.isDirectory() || !path.isFile()) {
                this.conn.server.logger.error("The file path is not a file: ${target}")
                return
            }
            HeaderFields.append(HeaderField(":path", path.fileName.getOrThrow()))
            let data = ByteBuffer.wrap(this.conn.hpackEncode.encode(HeaderFields))
            let pushId = Int64(this.conn.nextStreamPushID)
            let push_promise = PushPromiseFrame(this.stream.ID, 0, pushId, [data], 0)
            this.conn.conn.write(push_promise)
            // send header
            let file = File(path, Open(true, true))
            let strSplit: Array<String> = target.split(".")
            HeaderFields.clear()
            HeaderFields.append(HeaderField(":status", "200"))
            HeaderFields.append(HeaderField("content-length", "${file.length}", true))
            HeaderFields.append(HeaderField("last-modified", appendTime(file.info.lastModificationTime), true))
            HeaderFields.append(HeaderField("content-type", MimeType.getMimeType(strSplit[strSplit.size - 1]), true))
            HeaderFields.append(HeaderField("date", appendTime(), true))
            let headerData = this.conn.hpackEncode.encode(HeaderFields)
            let header = HeadersFrame(pushId, 4, [ByteBuffer.wrap(headerData)], 0)
            this.conn.conn.write(header)
            // send data
            let data_arr = Array<Byte>(conn.connCfg.MAX_FRAME_SIZE, item: 0)
            var length = file.read(data_arr)
            while (length > 0) {
                var first: Bool = false
                let push_data: DataFrame = if (length == conn.connCfg.MAX_FRAME_SIZE) {
                    first = true
                    DataFrame(pushId, 0, [ByteBuffer.wrap(data_arr)], 0)
                } else {
                    first = false
                    DataFrame(pushId, 1, [ByteBuffer.wrap(data_arr, 0, length)], 0)
                }
                if (length <= 0 && first) {
                    push_data.flags = 1
                }
                this.conn.conn.write(push_data)
                length = file.read(data_arr)
            }
            HeaderFields.clear()
        } catch (e: FSException) {
            this.conn.server.logger.warn("The path may not exist in the file system: ${target}")
        } catch (e: Exception) {
            this.conn.server.logger.error(e.message)
        } finally {
            return
        }
    }

    public override func header(): Header {
        return this.handlerHeader
    }

    public override func write(data: Array<UInt8>): Unit {
        this.body.write(data)
        return
    }

    public override func writeStatusCode(statusCode: Int64): Unit {
        if (statusCode < 100 || statusCode > 999) {
            throw Http2Exception("invalid writeStatusCode code.")
        }
        this.status = statusCode
    }

    public override func flush(): Unit {
        let arr: Array<UInt8> = Array<UInt8>(this.body.length, item: 0)
        this.body.read(arr)
        this.writeChunk(arr)
    }

    func serve(): Unit {
        let contents: String = this.req.header.get("Content-Type") ?? ""
        if (contents.contains("filename")) {
            try {
                parserContent(contents)
            } catch (e: Exception) {
                this.conn.server.logger.error(e.message)
            }
        }
        /* Write the information to be written into the body of httpresponse: server.handler.serveHTTP(response, this.req) -> response.writeFinished() */
        this.flush()
        return
    }

    private func parserContent(con: String) {
        let conindex: Int64 = con.indexOf("filename").getOrThrow()
        let scon: Int64 = con.indexOf('\"', conindex).getOrThrow()
        let sconex: Int64 = con.indexOf('\"', scon+1).getOrThrow()
        let filename: String = con.substring(scon+1,sconex-scon-1)
        let path: (String,String) = isFilePathValid(filename)
        var data: Array<UInt8> = Array<UInt8>()
        let fs: File = File(filename,Open(true,false))
        if (fs.canRead()) {
            data = fs.readToEnd()
            fs.flush()
            fs.close()
        } else {
            throw ReadException("Can not read file")
        }
        var fileData = StringBuilder()
        fileData.append("------WebKitFormBoundaryari0emH33oMihIU4\r\n")
        fileData.append("filename=\"" + path[0] + "\"")
        fileData.append("\r\n")
        fileData.append(String.fromUtf8(data))
        fileData.append("\r\n")
        fileData.append("------WebKitFormBoundaryari0emH33oMihIU4--")
        this.write(fileData.toString().toUtf8Array())
    }

    func write(lenData: Int64, dataB: Array<UInt8>, dataS: String): (Int64, String) {
        if (!this.wroteHeader) {
            this.writeHeader(200)
        }
        if (!bodyAllowedForStatus(this.status)) {
            return (0, "http2 ErrBodyNotAllowed")
        }
        this.wroteBytes += (dataB.size + dataS.size) // only one can be set
        if (this.sentContentLen != 0 && this.wroteBytes > this.sentContentLen) {
            return (0, "http2: handler wrote more than declared Content-Length")
        }

        var num: Int64 = if (!dataB.isEmpty()) {
            this.body.write(dataB)
            dataB.size
        } else {
            this.body.write(dataS.toUtf8Array())
            dataB.size
        }
        return (num, "")
    }

    func hasTrailers(): Bool {
        return this.trailers.size > 0
    }

    func hasNonemptyTrailers(): Bool {
        for (trailer in this.trailers) {
            if (!this.handlerHeader.getAll(trailer).isEmpty()) {
                return true
            }
        }
        return false
    }

    /*
     * Called for each Trailer header when the response header is written.
     * It points out that at the end of the response, the title needs to be written in the trailer.
     */
    func declareTrailer(key: String): Unit {
        let k: String = canonicalHeaderKey(key)
        if (!validTrailerHeader(k)) {
            return
        }
        var contains = false
        for (trailer in this.trailers where trailer == k) {
            contains = true
        }
        if (!contains) {
            this.trailers.append(k)
        }
    }

    /* Split V is constructed according to the "rules" in Section 7 of RFC 7230, and FN is called for each non empty element. */
    func foreachHeaderElement(str: String, fn: (String) -> Unit): Unit {
        var v: String = str.trim()
        if (v.isEmpty()) {
            return
        }
        if (!v.contains(",")) {
            fn(v)
            return
        }
        for (s in v.split(",") where !s.trim().isEmpty()) {
            fn(s)
        }
    }

    private func extractFlags(length: Int64, first: Bool, pushData: DataFrame) {
        if (length <= 0 && first) {
            pushData.flags = 1
        }
    }

    /* Write blocks from the body. However, since the body may bypass its blocking, sometimes P may be arbitrarily large.
     * Writechunk is also responsible for sending the header response (on the first block).
     * (n int, err error) => Int64, String
     */
    func writeChunk(data: Array<UInt8>): Int64 {
        if (!this.wroteHeader) {
            writeHeader(this.status)
        }
        let isHeadResp: Bool = match (this.req.method) {
            case HEAD => true
            case _ => false
        }
        this.req.method.toString().equals("HEAD")
        let len: Int64 = data.size
        if (!this.sentHeader) {
            if (writeChunkUtil(data, len, isHeadResp)) {
                return 0
            }
        }
        if (isHeadResp) {
            return len
        }
        if (len == 0 && !this.handlerDone) { return 0}
        if (this.handlerDone) {
            promoteUndeclaredTrailers()
        }
        /* The trailer is sent only when the server handler actually defines the trailer. */
        let hasNonemptyTrailers: Bool = hasNonemptyTrailers()
        let endStream: Bool = this.handlerDone && !hasNonemptyTrailers
        if (len > 0 || endStream) {
            let datas: String = String.fromUtf8(data)
            if (datas.contains("------WebKitFormBoundaryari0emH33oMihIU4\r\n") && datas.contains("------WebKitFormBoundaryari0emH33oMihIU4--") && datas.contains("filename=")) {
                let data_arr = Array<UInt8>(conn.connCfg.MAX_FRAME_SIZE, item: 0)
                var bodyData: ByteArrayStream = ByteArrayStream()
                bodyData.write(data)
                var length = bodyData.read(data_arr)
                while (length > 0) {
                    var first: Bool = false
                    let pushData: DataFrame = if (length == conn.connCfg.MAX_FRAME_SIZE) {
                        first = true
                        DataFrame(this.stream.ID, 0, [ByteBuffer.wrap(data_arr)], 0)
                    } else {
                        first = false
                        DataFrame(this.stream.ID, 1, [ByteBuffer.wrap(data_arr, 0, length)], 0)
                    }
                    extractFlags(length, first, pushData)
                    this.conn.conn.write(pushData)
                    length = bodyData.read(data_arr)
                }
            } else {
                this.conn.conn.write(writeDataPadded(this.stream.ID, endStream, data, 0))
            }
        }
        if (this.handlerDone && hasNonemptyTrailers) {
            H2WriteResHeaders(this.stream.ID,this.handlerHeader,this.trailers,true).writeFrameHeader(this.conn)
        }
        return len
    }

    func writeChunkUtil(arrBody: Array<UInt8>, len: Int64, isHeadResp: Bool): Bool {
        let (endStream, ctype, clen, date): (Bool, String, String, String) = getWRHparam(arrBody, len, isHeadResp)
        let h2WriteResHeaders: H2WriteResHeaders = H2WriteResHeaders(this.stream.ID, this.status,this.snapHeader,endStream,ctype,clen,date)
        h2WriteResHeaders.writeFrameHeader(this.conn)
        return endStream
    }

    func getWRHparam(arrBody: Array<UInt8>, len: Int64, isHeadResp: Bool): (Bool, String, String, String) {
        this.sentHeader = true
        let clen: String = if (bodyAllowedForStatus(this.status) && (len > 0 || !isHeadResp)) {
            itoa(len)
        } else {
            ""
        }
        handlerDone = true
        let hasContentType: Bool = false
        // If the Content-Encoding is non-blank, we shouldn't sniff the body. See Issue golang.org/issue/31753.
        let hasCE: Bool = false
        let ctype: String = if (!hasCE && !hasContentType && bodyAllowedForStatus(this.status) && len > 0) {
            "text/plain; charset=utf-8"
        } else {
            ""
        }
        let date: String = appendTime()
        return (((this.handlerDone && !hasTrailers() && len == 0) || isHeadResp), ctype, clen, date)
    }

    func writeHeader(code: Int64): Unit {
        if (this.wroteHeader) {
            return
        }
        if (code < 100 || code > 999) {
            throw Http2Exception("invalid WriteHeader code: ${code}.")
        }
        /* Processing header information */
        if (code >= 100 && code <= 199) {
            /* According to RFC 8297, we cannot clear the current title mapping */
            match (this.handlerHeader.get("Content-Length")) {
                case None => ()
                case _ => this.handlerHeader.remove("Content-Length")
            }
            match (this.handlerHeader.get("Transfer-Encoding")) {
                case None => ()
                case _ => this.handlerHeader.remove("Transfer-Encoding")
            }
            let endStream: Bool = this.handlerDone && !hasTrailers()
            H2WriteResHeaders(this.stream.ID, code, this.handlerHeader, endStream).writeFrameHeader(this.conn)
            return
        }
        this.wroteHeader = true
        this.status = code
        if (!headerIsEmpty(this.handlerHeader)) {
            // this.snapHeader = this.handlerHeader.clone()
            this.snapHeader = this.handlerHeader
        }
    }

    /* Allows HTTP handlers to set the tail after refreshing the header. */
    func promoteUndeclaredTrailers(): Unit {
        for ((k, vv) in this.handlerHeader) {
            if (!k.startsWith(TRAILERPREFIX)) {
                continue
            }
            let trailerKey: String = k.trimLeft(TRAILERPREFIX)
            declareTrailer(trailerKey)
            for (v in vv) {
                this.handlerHeader.add(canonicalHeaderKey(trailerKey), v)
            }
        }
    }

    func headerIsEmpty(header: Header): Bool {
        return match (header.iterator().next()) {
            case None => true
            case _ => false
        }
    }
}
