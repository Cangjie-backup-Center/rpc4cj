/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */
/**
 * @file The file declars the Reader class.
 */

package http2.http

import http2.tcp.*

let ZERO_CRLF_CRLF: Array<Byte> = b"0\r\n\r\n"



public class HttpReader {
    private var socket: SyncSockClient
    private var readTimeOut: Option<Duration> = None

    private var readBuf: Array<Byte> = Array<Byte>(4096, item: 0)
    private var allBuf: ByteArrayStream = ByteArrayStream()
    private var startLine: String = ""
    private var header: Header = Header()
    private var parsedIndex: Int64 = 0
    private var isParsingHeader: Bool = true
    private var contentLength: Int64 = -1
    private var isChunked: Bool = false
    private var bodyItemIndex = -1

    private var httpReaderSuspend: Bool = false
    private var readEnd = false
    private var closed = false

    private var myLenNum: Int64 = 0
    public init(socket: SyncSockClient) {
        this.socket = socket
    }

    public init(socket: SyncSockClient, readTimeOut: Option<Duration>) {
        this.socket = socket
        this.readTimeOut = readTimeOut
    }

    public func serverRun() {
        this.run(Option<Request>.None)
    }

    public func clientRun(req: Request) {
        this.run(Option<Request>.Some(req))
    }

    private func run(cr: Option<Request>): Unit {
        if (this.readEnd) {
            return
        }
        let requestMethod = match (cr) {
            case Some(v) => v.method.toString()
            case None => ""
        }
        while (true) {
            var lenNum = 0
            match (this.readTimeOut) {
                case Some(timeout) => lenNum = this.socket.read(this.readBuf, timeout)
                case None =>
                    try {
                        lenNum = this.socket.read(this.readBuf, Duration.millisecond*(100))
                    } catch (e: SocketTimeoutException) {
                        if (this.httpReaderSuspend) {
                            return
                        }
                        continue
                    }
            }
            if (lenNum <= 0) {
                break
            }
            this.myLenNum = lenNum /* This is to return the assignment operation done by http2server. Mark here */
            this.allBuf.write(this.readBuf.slice(0, lenNum))
            if (this.isParsingHeader) {
                this.parseHead()
                if (this.isParsingHeader) {
                    continue
                }
                this.filteHeader()
            }
            if (requestMethod == "HEAD") {
                break
            }
            if (this.isChunked) {
                let crlfCrlfIndex = indexOf(
                    this.allBuf.bytes().slice(this.bodyItemIndex, this.allBuf.length - this.bodyItemIndex),
                    ZERO_CRLF_CRLF)
                match (crlfCrlfIndex) {
                    case Some(x) => break
                    case None =>
                        this.filteBody(lenNum)
                        continue
                }
            } else {
                if (this.allBuf.length - this.parsedIndex >= contentLength) {
                    break
                }
                continue
            }
        }
        this.readEnd = true
    }

    protected func filteBody(lenNum: Int64) {
        if (this.bodyItemIndex == this.parsedIndex) {
            this.bodyItemIndex = this.allBuf.length - ZERO_CRLF_CRLF.size
        } else {
            this.bodyItemIndex += lenNum
        }
    }

    protected func filteHeader() {
        match (this.header.get("Content-Length")) {
            case Some(s) =>
                match (Int64.tryParse(s)) {
                    case Some(n) => this.contentLength = n
                    case None => HttpException("Content-Length is invalid: ${s}.")
                }
            case None => this.contentLength = -1
        }
        match (this.header.get("Transfer-Encoding")) {
            case Some(s) =>
                if (s == "chunked") {
                    this.isChunked = true
                }
            case None => ()
        }
        this.bodyItemIndex = this.parsedIndex
    }

    public func getData(): (String, Header, ByteArrayStream, ByteArrayStream) {
        var body: ByteArrayStream = this.parseBody()
        return (this.startLine, this.header, body, this.allBuf)
    }

    public func getUnresolve(): Array<Byte> {
        // Starting from 24 is to remove the connection preamble PRI * http/2.0\r\n\r\nsm\r\n\r\n
        return this.readBuf[24..this.myLenNum]
    }

    public func suspend(): Unit {
        if (this.httpReaderSuspend) {
            return
        }
        this.httpReaderSuspend = true
    }

    public func resume(): Unit {
        if (!this.httpReaderSuspend) {
            return
        }
        this.httpReaderSuspend = false
    }

    public func isSuspended(): Bool {
        return this.httpReaderSuspend
    }

    public func getSocket(): SyncSockClient {
        return this.socket
    }

    public func isReadEnd(): Bool {
        return this.readEnd
    }

    public func close() {
        this.closed = true
    }

    public func isClosed(): Bool {
        return this.closed
    }

    private func parseHead(): Unit {
        if (this.parsedIndex == 0) {
            var crlfIndex = (indexOf(this.allBuf.bytes(), CRLF) ?? return)
            this.parsedIndex = crlfIndex + CRLF.size
            this.startLine = String.fromUtf8(this.allBuf.bytes().slice(0, crlfIndex))
        }
        while (true) {
            match (indexOf(this.allBuf.bytes().slice(this.parsedIndex, this.allBuf.length - this.parsedIndex), CRLF)) {
                case Some(i) =>
                    if (i == 0) {
                        this.isParsingHeader = false
                        this.parsedIndex += (i + CRLF.size)
                        return
                    }
                    var oneLine = this.allBuf.bytes().slice(this.parsedIndex, i)
                    var colonIndex = indexOf(oneLine, b':') ?? -1
                    if (colonIndex == -1) {
                        throw HttpException("Header data is invalid")
                    }
                    var key = String.fromUtf8(oneLine.slice(0, colonIndex))
                    var val = String.fromUtf8(trim(oneLine.slice(colonIndex + 1, i - colonIndex - 1), TRIM_BYTE))
                    this.header.add(key, val)
                    this.parsedIndex += (i + CRLF.size)
                case None => return
            }
        }
    }

    private func parseBody(): ByteArrayStream {
        if (this.parsedIndex == this.allBuf.length) {
            return ByteArrayStream(0)
        }
        if (this.startLine == "PRI * HTTP/2.0") {
            let arr = ByteArrayStream(2)
            arr.read(b"SM")
            return arr
        }
        if (!this.isChunked) {
            var bufferSlice = this.allBuf.bytes()
            var body = ByteArrayStream(this.contentLength)
            body.write(bufferSlice.slice(this.parsedIndex, this.contentLength))
            return body
        } else {
            var body = ByteArrayStream(this.allBuf.length - this.parsedIndex)
            var bufferSlice = this.allBuf.bytes().slice(this.parsedIndex, this.allBuf.length - this.parsedIndex)
            do {
                var crlfIndex = match (indexOf(bufferSlice, CRLF)) {
                    case Some(x) => x
                    case None => throw HttpException("chunked data is invalid in the body")
                }
                var chunkLenStr = bufferSlice.slice(0, crlfIndex)
                var chunkLen = match (HexStringToUInt64(chunkLenStr)) {
                    case Some(x) => Int64(x)
                    case None => throw HttpException("chunked length data is invalid")
                }
                if (chunkLen == 0) {
                    break
                }
                body.write(bufferSlice.slice(crlfIndex + CRLF.size, chunkLen))
                var chunkStart = crlfIndex + CRLF.size + chunkLen + CRLF.size
                bufferSlice = bufferSlice.slice(chunkStart, bufferSlice.size - chunkStart)
            } while (true)
            return body
        }
    }
}

func HexStringToUInt64(arr: Array<Byte>): Option<UInt64> {
    var arrSize = arr.size
    var num: UInt64 = 0
    for (i in 0..arrSize) {
        var b = arr[i]
        if (b'0' <= b && b <= b'9') {
            b = b - b'0'
        } else if (b'a' <= b && b <= b'f') {
            b = b - (b'a' - 10)
        } else if (b'A' <= b && b <= b'F') {
            b = b - (b'A' - 10)
        } else {
            return None
        }
        num = num * 16 + UInt64(b)
    }
    return Some(num)
}
