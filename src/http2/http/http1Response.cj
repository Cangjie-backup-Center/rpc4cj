/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the Response function.
 */

package http2.http

from net import http.*

let HEADER_TRANSFER_ENCODING_KEY: String = "Transfer-Encoding"
let HEADER_CONTENT_LENGTH_KEY: String = "Content-Length"
let HEADER_DATE_KEY: String = "Data"
let HEADER_CONNECTION_KEY: String = "Connection"
let HEADER_CONTENT_TYPE_KEY: String = "Content-Type"
let CRLF_STR: String = "\r\n"
let CHAR_ZERO: UInt32 = 48
let UInt64ToHex: Utf8View = "0123456789abcdef".utf8View
let SNIFF_LEN = 512


func UInt64ToHexString(n: UInt64): Array<Byte> {
    var num: UInt64 = n
    var arrSize: Int64 = 0
    for (i in 0..16) {
        if(num > 0) {
            arrSize++
            num = num >> 4
        } else {
            break
        }
    }

    var arr = Array<Byte>(arrSize, item: UInt8(CHAR_ZERO))
    var mask: UInt64 = 0x0f
    var idx = 0
    num = n
    for (i in arrSize-1..-1:-1) {
        if (num > 0) {
            var item = num & mask
            arr[i] = UInt64ToHex[Int64(item)]
            num = num >>4
        } else {
            break
        }
    }
    return arr
}

public open class Http1Response <: ResponseWriteStream {
    protected var req: Request
    protected var sock: SyncSockClient

    protected var status: Int64 = HttpStatusCode.STATUS_OK
    protected var header_: Header = Header()
    protected var body: ByteArrayStream = ByteArrayStream()

    protected var isChunked: Bool = false
    protected var wroteHeader: Bool = false

    protected init(req: Request, sock: SyncSockClient) {
        this.req = req
        this.sock = sock
    }

    public func header(): Header {
        return this.header_
    }

    public func writeStatusCode(statusCode: Int64): Unit {
        if (statusCode < 100 || statusCode > 999) {
            throw HttpException("invalid writeStatusCode code")
        }
        this.status = statusCode
    }

    public func write(data: Array<Byte>): Unit {
        body.write(data)
    }

    public func flush(): Unit {
        this.isChunked = true
        this.chunkedWrite(this.body.bytes())
        this.sock.flush()
        this.body.clear()
    }

    public func writeFinished() {
        if (!this.isChunked) {
            match (this.header_.get(HEADER_TRANSFER_ENCODING_KEY)) {
                case Some(v) =>
                    if (v == "chunked") {
                        this.isChunked = true
                    }
                case None => ()
            }
        }
        if (!this.isChunked) {
            var buffer: StringBuilder = StringBuilder()
            let bodyData: Array<Byte> = this.body.bytes()
            this.writeStartLine(buffer)
            let contentLength = bodyData.size
            buffer.append(HEADER_CONTENT_LENGTH_KEY).append(": ").append(contentLength).append(CRLF_STR)
            this.writeHeaderText(buffer, bodyData)
            buffer.append(CRLF_STR)
            let headerSize = buffer.byteCount()
            this.sock.write(unsafe { buffer.rawData().slice(0, headerSize)})
            if (this.req.method != RequestMethod.HEAD) {
                this.sock.write(bodyData)
                this.body.clear()
            }
        } else {
            this.flush()
            this.sock.write(ZERO_CRLF_CRLF)
        }
        this.sock.flush()
    }

    private func chunkedWrite(data: Array<Byte>): Unit {
        let dataSize = data.size
        if (!this.wroteHeader) {
            this.wroteHeader = true
            var buffer: StringBuilder = StringBuilder()
            this.writeStartLine(buffer)
            this.writeHeaderText(buffer, data)
            buffer.append(HEADER_TRANSFER_ENCODING_KEY).append(": ").append("chunked").append(CRLF_STR)
            buffer.append(CRLF_STR)
            let headerSize = buffer.byteCount()
            this.sock.write(unsafe {buffer.rawData().slice(0, headerSize)})
            if (this.req.method == RequestMethod.HEAD) {
                return
            }
        }
        if (dataSize == 0) {
            return
        }
        var lengthHex = UInt64ToHexString(UInt64(dataSize))
        this.sock.write(lengthHex)
        this.sock.write(CRLF)
        this.sock.write(data)
        this.sock.write(CRLF)
    }

    private func writeStartLine(headerBuf: StringBuilder): Unit {
        var version = if (this.req.protoAtLeast(1, 1)) {
            "HTTP/1.1"
        } else {
            "HTTP/1.0"
        }
        var text = STATUS_TEXT[this.status]
        headerBuf.append(version).append(' ')
        headerBuf.append(this.status).append(' ')
        headerBuf.append(text).append(CRLF_STR)
    }

    private func writeHeaderText(headerBuf: StringBuilder, data: Array<Byte>) {
        headerBuf.append(HEADER_DATE_KEY).append(": ")
        appendTime(headerBuf)
        headerBuf.append(CRLF_STR)

        var connection: String
        if (req.protoAtLeast(1, 1)) {
            connection = "keep-alive"
        } else {
            connection = "close"
        }
        connection = this.req.header.get(HEADER_CONNECTION_KEY) ?? connection
        connection = this.header_.get(HEADER_CONNECTION_KEY) ?? connection
        headerBuf.append(HEADER_CONNECTION_KEY).append(": ").append(connection).append(CRLF_STR)
        let defultContentType = DetectContentType(data)
        let contentType = this.header_.get(HEADER_CONTENT_TYPE_KEY) ?? defultContentType
        headerBuf.append(HEADER_CONTENT_TYPE_KEY).append(": ").append(contentType).append(CRLF_STR)

        var xOptions = this.req.header.get("X-Content-Type-Options") ?? ""
        if (!xOptions.isEmpty()) {
            headerBuf.append("X-Content-Type-Options: ").append(xOptions).append(CRLF_STR)
        }

        for ((ks,v) in this.header_) {
            if (ks == HEADER_CONTENT_TYPE_KEY || (ks == HEADER_TRANSFER_ENCODING_KEY && this.isChunked)) {
                continue
            }
            var k = HeaderDfaUtil.canonicalHeaderKey(ks)
            headerBuf.append(k).append(": ")
            for ( i in v ) {
                headerBuf.append(i).append(';')
            }
            headerBuf.removeLast()
            headerBuf.append(CRLF_STR)
        }
    }
}

public func setCookie(w: ResponseWriteStream, cookie: Cookie): Unit {
    var v = cookie.toString()
    if (v != "") {
        w.header().add("Set-Cookie", v)
    }
}

