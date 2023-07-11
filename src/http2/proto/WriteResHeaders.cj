/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file handle the response header class.
 */

package http2.proto

/* It is a request to write a header file and 0+ consecutive frames from the server handler for the HTTP response header or tail file. */
open class H2WriteResHeaders {
    public var streamID: Int64 = 0
    /* 0 means no ": status" line */
    protected var httpResCode: Int64 = 0
    protected var header: Header
    /* If not nil, which keys of H are written. Zero means all. */
    protected var trailers: LinkedList<String> = LinkedList<String>()
    protected var endStream: Bool

    protected var date: String = ""
    protected var contentType: String = ""
    protected var contentLength: String = ""

    public init(streamID: Int64, header: Header, trailers: LinkedList<String>, endStream: Bool) {
        this(streamID, 0, header, endStream, "", "", "")
        this.trailers = trailers
    }

    public init(streamID: Int64, httpResCode: Int64, header: Header, endStream: Bool) {
        this(streamID, httpResCode, header, endStream, "", "", "")
    }

    public init(streamID: Int64, httpResCode: Int64, header: Header, endStream: Bool,
                contentType: String, contentLength: String, date: String) {
        this.streamID = streamID
        this.httpResCode = httpResCode
        this.header = header
        this.endStream = endStream
        this.contentType = contentType
        this.contentLength = contentLength
        this.date = date
    }

    /* The header of the response is processed and compressed to generate a header frame, which is stored in Conn's serverConn */
    let arrHeaderField: LinkedList<HeaderField> = LinkedList<HeaderField>()
    func writeFrameHeader(serverConn: H2ServerConn) {
        arrHeaderField.clear()
        if (this.httpResCode != 0) {
            arrHeaderField.append(HeaderField(":status", httpCodeString(this.httpResCode)))
        }
        encodeHeaders(arrHeaderField)
        if (!this.contentType.isEmpty()) {
            arrHeaderField.append(HeaderField("content-type", this.contentType))
        }
        if (!this.contentLength.isEmpty()) {
            arrHeaderField.append(HeaderField("content-length", this.contentLength))
        }
        if (!this.date.isEmpty()) {
            arrHeaderField.append(HeaderField("date", this.date, true))
        }
        encKV(arrHeaderField)
        /* Compress the response header */
        let headerBlock: Array<UInt8> = serverConn.hpackEncode.encode(arrHeaderField)
        let isTrailersEmpty: Bool = this.trailers.isEmpty()
        if (headerBlock.size == 0 && isTrailersEmpty) {
            throw Http2Exception("unexpected empty hpack.")
        }
        splitHeaderBlock(serverConn, headerBlock)
    }

    func encKV(arr: LinkedList<HeaderField>): Unit {
        let buf = StringBuilder()
        for ((name, values) in this.header) {
            for (i in 0..values.size) {
                if (i == 0) {
                    buf.append(values[i])
                } else {
                    buf.append(";")
                    buf.append(values[i])
                }
            }
            arr.append(HeaderField(name, buf.toString()))
            buf.clear()
        }
    }

    func encodeHeaders(arr: LinkedList<HeaderField>): Unit {
        for (key in this.trailers) {
            let vv = this.header.getAll(key)
            let (k, ascii): (String, Bool) = lowerHeader(key)
            if (!ascii) {
                continue
            }
            if (!validWireHeaderFieldName(k)) {
                continue
            }
            let isTE: Bool = k.equals("transfer-encoding")
            for (v in vv) {
                if (!validHeaderFieldValue(v)) {
                    continue
                }
                if (isTE && !v.equals("trailers")) {
                    continue
                }
                arr.append(HeaderField(k, v))
            }
        }
    }

    func writeHeaderBlock(serverConn: H2ServerConn, frag: Array<UInt8>, firstFrag: Bool, endHeaders: Bool): Unit {
        //EndHeaders: lastFrag
        if (firstFrag) {
            let headersFrame: Http2Frame = writeHeadersFrame(this.streamID, frag, this.endStream, endHeaders, 0)
            serverConn.conn.write(headersFrame)
        } else {
            let continuationFrame: Http2Frame = writeContinuation(this.streamID, endHeaders, frag)
            serverConn.conn.write(continuationFrame)
        }
    }

    func splitHeaderBlock(serverConn: H2ServerConn, headerData: Array<UInt8>): Unit {
        let maxFrameSize = serverConn.connCfg.MAX_FRAME_SIZE //maxFrameSize: UInt32
        var first: Bool = true
        var headerBlock: Array<UInt8> = headerData
        while (headerBlock.size > 0) {
            var frag: Array<UInt8> = headerBlock
            if (frag.size > maxFrameSize) {
                frag = frag[0..maxFrameSize]
            }
            if (frag.size == headerBlock.size) {
                headerBlock = Array<UInt8>()
            } else {
                headerBlock = headerBlock[frag.size..headerBlock.size]
            }
            this.writeHeaderBlock(serverConn, frag, first, headerBlock.isEmpty())
            first = false
        }
    }

}
