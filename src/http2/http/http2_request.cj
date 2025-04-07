/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the H2Request class.
 */

package rpc4cj.http2.http

internal import rpc4cj.http2.hpack.*
internal import rpc4cj.http2.frame.*
internal import rpc4cj.http2.buffer.*

/**
 * The class is H2Request
 * @author liyanqing14
 * @since 0.29.3
 */
public open class H2Request {
    protected var hReq:         ?HttpRequest            = None
    protected var decode:       ?Decoder            = None
    protected var myBodyStream: ?ByteArrayStream    = None
    protected var isEndStream:  Bool                = false
    protected var isEndHeader:  Bool                = false
    protected var isdecoded:    Bool                = false
    protected let unknownFrames: LinkedListHttp2<Http2Frame>
    protected var mydatas:      LinkedListHttp2<DataFrame>
    // protected var myheaders:    LinkedListHttp2<HeaderFrame>
    private let muLock:         ReentrantMutex     = ReentrantMutex()
    public prop req:        HttpRequest     { get() { return hReq.getOrThrow() }}
    public prop endStream:  Bool        { get() { return this.isEndStream && this.isEndHeader}}
    var blocksArr = ArrayList<Byte>()
    var headersCount = 0
    var isContinueation = false
    /* http1 request */
    public prop method: String {
            get() {return this.req.method}
        }
    public prop url: URL {
            get() {return this.req.url}
       }
    // public mut prop proto: Protocol {
    //         get() {return this.req.version}
    //         set(value) {this.req.version = value}
    //     }
    // public mut prop protoMajor: Int64 {
    //         get() {return this.req.protoMajor}
    //         set(value) {this.req.protoMajor = value}
    //     }
    // public mut prop protoMinor: Int64 {
    //         get() {return this.req.protoMinor}
    //         set(value) {this.req.protoMinor = value}
    //     }
    public prop header: HttpHeaders {
            get() {return this.req.headers}
        }
    public prop body: InputStream {
            get() {return this.req.body}
        }
    // public mut prop transferEncoding: ArrayList<String> {
    //         get() {return this.req.transferEncoding}
    //         set(value) {this.req.transferEncoding = value}
    //     }
    // public mut prop form: Form {
    //         get() {return this.req.form}
    //         set(value) {this.req.form = value}
    //     }
    public prop trailer: HttpHeaders {
            get() {return this.req.trailers}
        }
    public prop requestURI: String {
            get() {return this.req.url.path}
        }
    // public prop contentLength: Int64 {
    //         get() {return this.req.contentLength}
    //     }

    /**
     * The Function is init constructor
     *
     * @param req of Request
     * @since 0.29.3
     */
    public init (req: HttpRequest) {
        this.hReq = req
        // this.myheaders = LinkedListHttp2<HeaderFrame>()
        this.mydatas = LinkedListHttp2<DataFrame>()
        this.unknownFrames = LinkedListHttp2<Http2Frame>()
        match (req.body) {
            case byteStr: ByteArrayStream => this.myBodyStream = byteStr
            case _ => ()
        }
    }

    /**
     * The Function is init constructor
     *
     * @param req of Request
     * @since 0.29.3
     */
    public init (decode: Decoder) {
        this.hReq = None
        this.decode = decode
        this.myBodyStream = None
        // this.myheaders = LinkedListHttp2<HeaderFrame>()
        this.mydatas = LinkedListHttp2<DataFrame>()
        this.unknownFrames = LinkedListHttp2<Http2Frame>()
    }


    /**
     * The Function is init constructor
     *
     * @param method of RequestMethod
     * @param urlStr of String
     * @since 0.29.3
     */
    public init (method: RequestMethod, urlStr: String) {
        this.hReq = HttpRequestBuilder().method(method.toString()).url(urlStr).version(HTTP2_0).build()  //HttpRequest(method, urlStr)
        // this.myheaders = LinkedListHttp2<HeaderFrame>()
        this.mydatas = LinkedListHttp2<DataFrame>()
        this.unknownFrames = LinkedListHttp2<Http2Frame>()
    }

    public init (method: RequestMethod, urlStr: String, body: Array<UInt8>) {
        this.hReq = HttpRequestBuilder().method(method.toString()).url(urlStr).version(HTTP2_0).body(body).build()  //HttpRequest(method, urlStr)
        // this.myheaders = LinkedListHttp2<HeaderFrame>()
        this.mydatas = LinkedListHttp2<DataFrame>()
        this.unknownFrames = LinkedListHttp2<Http2Frame>()
    }

    /**
     * The Function is appendHeader
     *
     * @param head of Http2Frame
     * @since 0.29.3
     */
    public func appendHeader(head: HeaderFrame) {
        match (this.hReq) {
            case Some(_) => return
            case None => ()
        }
        if (this.isEndHeader) {
            this.unknownFrames.append(head)
        }
        // this.myheaders.append(head)
        match ((head as HeadersFrame)) {
            case Some(_) => headersCount ++
            case None => ()
        }
        match ((head as ContinuationFrame)) {
            case Some(_) => isContinueation = true
            case None => ()
        }
        for (bytes in head.headerBlocks) {
            this.blocksArr.appendAll(ByteBufferToArray(bytes))
        }
        if (head.getFlag(0x4)) {
            this.isEndHeader = true
        }
        if (head.getFlag(0x1)) {
            this.isEndStream = true
        } else {
            if (headersCount > 1) {
                throw Http2Exception() // Sends a second HEADERS frame without the END_STREAM flag -> The endpoint MUST respond with a stream error of type PROTOCOL_ERROR.
            }
        }
        if (this.isEndHeader && this.isEndStream) {
            this.rawCreatResquest()
        }
    }

    /**
     * The Function is appendData
     *
     * @param data of Http2Frame
     * @since 0.29.3
     */
    public func appendData(data: DataFrame) {
        match (this.hReq) {
            case Some(_) => return
            case None => ()
        }
        if (this.isEndStream) {
            throw Http2Exception("Sends a DATA frame after sending RST_STREAM frame, The endpoint MUST treat this as a stream error of type")  // Sends a DATA frame after sending RST_STREAM frame, The endpoint MUST treat this as a stream error of type
        }
        if (isContinueation && !this.isEndHeader) {
            throw Http2Exception()  // Sends a CONTINUATION frame followed by any frame other than CONTINUATION -> The endpoint MUST treat this as a connection error of type PROTOCOL_ERROR.
        }
        this.mydatas.append(data)
        if (data.getFlag(0x4)) {
            this.isEndHeader = true
        }
        if (data.getFlag(0x1)) {
            this.isEndStream = true
        }
        if (this.isEndHeader && this.isEndStream) {
            this.rawCreatResquest()
        }
    }

    /**
     * The Function is rawCreatResponse
     *
     * @return Type of Bool
     * @since 0.29.3
     */
    func rawCreatResquest(): Unit {
        synchronized(muLock) {
            var http1Method: ?RequestMethod = None
            var http1Path = ""
            var http1Scheme = ""
            var http1Authority = ""
            var emptyPath = true
            while (!this.isdecoded) {
                let reqHeader = HttpHeaders()
                let headerFields: Array<HeaderField> = unsafe {this.decode.getOrThrow().decode(this.blocksArr.getRawArray()[0..blocksArr.size])}
                for (i in 0..headerFields.size) {
                    let headerField = headerFields[i]
                    if (headerField.isPseudo()) {
                        if (i >= 4) {
                            throw Http2Exception()  // Sends a HEADERS frame that contains a pseudo-header field that appears in a header block after a regular header field-> The endpoint MUST respond with a stream error of type PROTOCOL_ERROR.
                        }
                        match (headerField.name) {
                            case ":method"    => 
                                http1Method = match(http1Method){
                                    case Some(_) => throw Http2Exception()
                                    case None => getRequestMethod(headerField.value)
                                }
                            case ":path"      => 
                                http1Path = if (headerField.value != "" && http1Path == "") {
                                    emptyPath = false
                                    headerField.value
                                } else {
                                    throw Http2Exception()
                                }
                            case ":scheme"    => 
                                http1Scheme    =  if (!headerField.value.isEmpty() && http1Scheme.isEmpty()) {
                                    headerField.value
                                } else {
                                    throw Http2Exception()
                                }
                            case ":authority" => http1Authority = headerField.value
                            case _            => throw Http2Exception()
                        }
                    } else {
                        for (c in headerField.name.toRuneArray() where c.isUpperCase()) {
                            throw Http2Exception() // HTTP Header Fields, Sends a HEADERS frame that contains the header field name in uppercase letters, The endpoint MUST respond with a stream error of type PROTOCOL_ERROR.
                        }
                        if (headerField.name == "connection" || headerField.name == "Connection") {
                            throw Http2Exception() // Sends a HEADERS frame that contains the connection-specific header field -> The endpoint MUST respond with a stream error of type PROTOCOL_ERROR.
                        }
                        if (headerField.name == "te" && headerField.value != "trailers") {
                            throw Http2Exception() // Sends a HEADERS frame that contains the TE header field with any value other than "trailers" -> The endpoint MUST respond with a stream error of type PROTOCOL_ERROR.
                        }
                        reqHeader.add(headerField.name, headerField.value)
                    }
                }
                if (emptyPath) {
                    throw Http2Exception()
                }
                setReqField (http1Method.getOrThrow(), "${http1Scheme}://${http1Authority}${http1Path}" , reqHeader)
            }
        }
    }

    protected func setReqField(http1Method: RequestMethod, urlpath: String, header: HttpHeaders) {
        this.hReq = HttpRequestBuilder().method(http1Method.toString()).url(urlpath).version(HTTP2_0).build()//HttpRequest(http1Method, urlpath)
        this.req.headers.del("User-Agent")  // Delete standard library defaults: User-Agent
        for ((k,value) in header){
            for (v in value) {
                this.req.headers.set(k,v)
            }
        }
        this.isdecoded = true
        let body = (this.req.body as ByteArrayStream).getOrThrow()
        for (d in this.mydatas) {
            for (data in d.data) {
                body.write(ByteBufferToArray(data))
            }
        }

        var lv: ArrayList<String> = collectArrayList<String>(this.req.headers.get("content-length"))
        if (lv.size > 0 && lv[0] != body.length.toString()) {
            throw Http2Exception()
        }

    }
}
