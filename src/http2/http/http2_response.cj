/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the H2Response class.
 */

package rpc4cj.http2.http

internal import compress.zlib.*
internal import std.collection.*
internal import encoding.url.*
internal import net.tls.*
internal import std.fs.*
internal import std.io.*
internal import rpc4cj.http2.buffer.*
internal import encoding.json.*
internal import std.os.posix.*
internal import encoding.hex.*
internal import std.time.*
internal import rpc4cj.http2.exceptions.*
internal import rpc4cj.http2.tcp.*
internal import net.http.*
internal import std.convert.*
internal import std.sync.*
internal import std.unicode.*
internal import std.net.*

/**
 * The class is H2Response
 * @since 0.29.3
 */
let default = HeaderStaticTable.getIndex(1)
let headerFields = Array<HeaderField>(128, repeat: default)
let myproto: String = "HTTP/2.0"




public open class H2Response {
    protected let decode: Decoder
    protected var respOpt: ?H1Response
    protected var hReq: ?H2Request = None
    let body = SyncByteArrayStream()
    protected var isEndStream: Bool = false
    protected var isEndHeader: Bool = false
    protected var myheader = HttpHeaders()
    protected var myheaders: LinkedListHttp2<HeadersFrame>
    protected var mydatas: ArrayList<DataFrame>
    protected let unknownFrames: LinkedListHttp2<Http2Frame>
    var tempBuf: Array<UInt8> = Array<UInt8>(1024, repeat: 0)
    protected var isGzip: Bool = false
    public let streamQueue: SyncQueue<Option<Array<Byte>>> = SyncQueue<Option<Array<Byte>>>()
    
    /**
     * The Function is init constructor
     *
     * @param decode of Decoder
     * @since 0.29.3
     */
    public init(decode: Decoder) {
        this.decode = decode
        this.respOpt = None
        this.myheaders = LinkedListHttp2<HeadersFrame>()
        this.mydatas = ArrayList<DataFrame>()
        this.unknownFrames = LinkedListHttp2<Http2Frame>()
    }

    /**
     * The Function is appendHeader
     *
     * @param head of Http2Frame
     * @since 0.29.3
     */
    public func appendHeader(head: HeadersFrame) {
        if (this.isEndStream) {
            return this.unknownFrames.append(head)
        }
        this.myheaders.append(head)
        if (head.getFlag(0x4)) {
            this.isEndHeader = true
        }
        if (head.getFlag(0x1)) {
            this.isEndStream = true
        }
    }

    public func appendStreamHeader(head: HeadersFrame) {
        if (this.isEndStream) {
            return this.unknownFrames.append(head)
        }
        this.myheaders.append(head)
        if (head.getFlag(0x4)) {
            this.isEndHeader = true
        }
        if (head.getFlag(0x1)) {
            this.isEndStream = true
            this.streamQueue.put(Option<Array<Byte>>.None)
        }
    }

    public func appendStreamData(data: DataFrame) {
        if (this.isEndStream) {
            return this.unknownFrames.append(data)
        }
        if (!isGzip) {
            for (d in data.data) {
                let bytes = ByteBufferToArray(d)
                this.streamQueue.put(Some(bytes))
                this.body.write(bytes)
            }
        } else {
            let gzipinput = ByteArrayStream()
            for (d in data.data) {
                let bytes = ByteBufferToArray(d)
                gzipinput.write(bytes)
                this.streamQueue.put(Some(bytes))
            }
            var decompressInputStream = DecompressInputStream(gzipinput, wrap: GzipFormat, bufLen: 10000)
            while (true) {
                var readNum = decompressInputStream.read(tempBuf)
                if (readNum <= 0) {
                    break
                } 
                let utf8data = tempBuf[0..readNum]
                this.body.write(utf8data)
            }
        }
        if (data.getFlag(0x1)) {
            this.isEndStream = true
            this.streamQueue.put(Option<Array<Byte>>.None)
        }
    }

    /**
     * The Function is appendData
     *
     * @param data of Http2Frame
     * @since 0.29.3
     */
    public func appendData(data: DataFrame) {
        if (this.isEndStream) {
            return this.unknownFrames.append(data)
        }
        this.mydatas.append(data)
        if (data.getFlag(0x1)) {
            this.isEndStream = true
        }
    }

    /**
     * The Function is rawCreatResponse
     *
     * @return Type of Bool
     * @since 0.29.3
     */
    public func doCreateStreamResponse(requ: H2Request) {
        doCreateResponse(requ)
    }

    public func getResponse(): H1Response {
        while(true) {
            match(this.respOpt) {
                case Some(v) => return v
                case None => continue
            }
        }
        throw Exception()
    }

    private func doCreateResponse(requ: H2Request) {
        var contentLen = 0
        let allData = ByteArrayStream()
        var statInt = 200
        for (h in this.myheaders) {
            for (block in h.headerBlocks) {
                let headerFieldsSize: Int64 = decode.decode(ByteBufferToArray(block), headerFields)

                // Add request line
                var index = 0
                while (index < headerFieldsSize && headerFields[index].name != ":status") {
                    index++
                }
                if (index != headerFieldsSize) {
                    statInt = Int64.parse(headerFields[index].value)
                    allData.write("${myproto} ${headerFields[index].value}\n".toArray())
                    if(headerFields[index].name.startsWith(":")) {
                        this.myheader.add(headerFields[index].name.removePrefix(":"), headerFields[index].value)
                    } else {
                        this.myheader.add(headerFields[index].name, headerFields[index].value)    
                    }
                }
                // Add request header
                for (i in 0..headerFieldsSize where headerFields[i].name != ":status") {
                    if (headerFields[i].name == "content-encoding" && headerFields[i].value == "gzip") {
                        this.isGzip = true
                    }
                    allData.write("${headerFields[i].name}: ${headerFields[i].value}\n".toArray())
                    if(headerFields[i].name.startsWith(":")) {
                        this.myheader.add(headerFields[i].name.removePrefix(":"), headerFields[i].value)
                    } else {
                        this.myheader.add(headerFields[i].name, headerFields[i].value)
                    }
                    if (headerFields[i].name == "content-length" || headerFields[i].name == "Content-Length") {
                        contentLen = Int64.parse(headerFields[i].value)
                    }
                }
            }
        }
        let respTemp = H1Response(myproto, UInt16(statInt), this.myheader, HttpHeaders(), body, allData, 2, 0, contentLen)
        this.respOpt = Some(respTemp)
        respTemp.request = requ.req
        this.hReq = requ
    }

    public func rawCreatResponse(requ: H2Request): Bool {
        let allData = ByteArrayStream()
        try {
            doCreateResponse(requ)
            match (requ.req.method) {
                case "HEAD" => ()
                case _ =>
                    allData.write("\n".toArray())
                    if (this.isGzip) {
                        gzipDeCompress(ByteArrayStream(), body, allData)
                    } else {
                        dataCopy(body, allData)
                    }
            }
            return true
        } catch (e: Exception) {
            e.printStackTrace()
            return false
        }
    }

    func dataCopy(output1: OutputStream, output2: OutputStream) {
        for (d in this.mydatas) {
            for (data in d.data) {
                let bytes = ByteBufferToArray(data)
                output1.write(bytes)
                output2.write(bytes)
            }
        }
    }

    func gzipDeCompress(input: ByteArrayStream, output1: OutputStream, output2: OutputStream): Unit {
        for (d in this.mydatas) {
            for (data in d.data) {
                input.write(ByteBufferToArray(data))
            }
        }
        var decompressInputStream = DecompressInputStream(input, wrap: GzipFormat, bufLen: 10000)
        while (true) {
            var readNum = decompressInputStream.read(tempBuf)
            if (readNum <= 0) {
                break
            } 
            let utf8data = tempBuf[0..readNum]
            output1.write(utf8data)
            output2.write(utf8data)
        } 
        decompressInputStream.close()
    }

    /**
     * The Function is write
     *
     * @param w of WriteStream
     * @since 0.29.3
     */
    public func getBody(): Array<Byte> {
        let byteas = ByteArrayStream()
        resp.copyTo(byteas)
        return byteas.readToEnd()
    }

    public prop resp: H1Response {
        get() {
            return this.respOpt.getOrThrow()
        }
    }

    public prop endStream: Bool {
        get() {
            return this.isEndStream
        }
    }

    public prop data: Array<DataFrame> {
        get() {
            return unsafe {this.mydatas.getRawArray()[0..this.mydatas.size]}
        }
    }
}

