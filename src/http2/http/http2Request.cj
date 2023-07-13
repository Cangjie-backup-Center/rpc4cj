/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the H2Request class.
 */

package http2.http

import http2.hpack.*
import http2.frame.*
import http2.buffer.*

/**
 * The class is H2Request
 * @author liyanqing14
 * @since 0.29.3
 */
public open class H2Request {
    protected var hReq:         ?Request            = None
    protected var decode:       ?Decoder            = None
    protected var myBodyStream: ?ByteArrayStream    = None
    protected var isEndStream:  Bool                = false
    protected var isEndHeader:  Bool                = false
    protected var isdecoded:    Bool                = false
    protected let unknownFrames: LinkedList<Http2Frame>
    protected var mydatas:      LinkedList<DataFrame>
    // protected var myheaders:    LinkedList<HeaderFrame>
    private let muLock:         ReentrantMutex     = ReentrantMutex()
    public prop req:        Request     { get() { return hReq.getOrThrow() }}
    public prop endStream:  Bool        { get() { return this.isEndStream && this.isEndHeader}}
    var blocksArr = ArrayList<Byte>()
    var headersCount = 0
    var isContinueation = false
    /* http1 request */
    public mut prop method: RequestMethod {
            get() {return this.req.method}
            set(value) {this.req.method = value}
        }
    public mut prop url: URL {
            get() {return this.req.url}
            set(value) {this.req.url = value}
        }
    public mut prop proto: String {
            get() {return this.req.proto}
            set(value) {this.req.proto = value}
        }
    public mut prop protoMajor: Int64 {
            get() {return this.req.protoMajor}
            set(value) {this.req.protoMajor = value}
        }
    public mut prop protoMinor: Int64 {
            get() {return this.req.protoMinor}
            set(value) {this.req.protoMinor = value}
        }
    public mut prop header: Header {
            get() {return this.req.header}
            set(value) {this.req.header = value}
        }
    public mut prop body: InputStream {
            get() {return this.req.body}
            set(value) {this.req.body = value}
        }
    public mut prop transferEncoding: ArrayList<String> {
            get() {return this.req.transferEncoding}
            set(value) {this.req.transferEncoding = value}
        }
    // public mut prop host: String {
    //         //get() {return this.req.host}
    //         get() {return this.req.url.hostName}
    //         //set(value) {this.req.host = value}
    //         set(value) {this.req.url.hostName = value}
    //     }
    public mut prop form: Form {
            get() {return this.req.form}
            set(value) {this.req.form = value}
        }
    // public mut prop postForm: Form {
    //         get() {return this.req.postForm}
    //         set(value) {this.req.postForm = value}
    //     }
    public mut prop trailer: Header {
            get() {return this.req.trailer}
            set(value) {this.req.trailer = value}
        }
    public mut prop requestURI: String {
            get() {return this.req.requestURI}
            set(value) {this.req.requestURI = value}
        }
    public prop contentLength: Int64 {
            get() {return this.req.contentLength}
        }

    /**
     * The Function is init constructor
     *
     * @param req of Request
     * @since 0.29.3
     */
    public init (req: Request) {
        this.hReq = req
        // this.myheaders = LinkedList<HeaderFrame>()
        this.mydatas = LinkedList<DataFrame>()
        this.unknownFrames = LinkedList<Http2Frame>()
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
        // this.myheaders = LinkedList<HeaderFrame>()
        this.mydatas = LinkedList<DataFrame>()
        this.unknownFrames = LinkedList<Http2Frame>()
    }


    /**
     * The Function is init constructor
     *
     * @param method of RequestMethod
     * @param urlStr of String
     * @since 0.29.3
     */
    public init (method: RequestMethod, urlStr: String) {
        this.hReq = Request(method, urlStr)
        // this.myheaders = LinkedList<HeaderFrame>()
        this.mydatas = LinkedList<DataFrame>()
        this.unknownFrames = LinkedList<Http2Frame>()
    }

    /**
     * The Function is appendHeader
     *
     * @param head of Http2Frame
     * @since 0.29.3
     */
    public func appendHeader(head: HeaderFrame) {
        match (this.hReq) {
            case Some(v) => return
            case None => ()
        }
        if (this.isEndHeader) {
            this.unknownFrames.append(head)
        }
        // this.myheaders.append(head)
        match ((head as HeadersFrame)) {
            case Some(v) => headersCount ++
            case None => ()
        }
        match ((head as ContinuationFrame)) {
            case Some(v) => isContinueation = true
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
            case Some(v) => return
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
                let reqHeader = Header()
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
                                    case Some(v) => throw Http2Exception()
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
                        for (c in headerField.name where c.isUpperCase()) {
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

    protected func setReqField(http1Method: RequestMethod, urlpath: String, header: Header) {
        this.hReq = Request(http1Method, urlpath)
        this.req.header.remove("User-Agent")  // Delete standard library defaults: User-Agent
        this.protoMajor = 2
        this.protoMinor = 0
        this.proto = myproto
        this.req.header = header
        this.isdecoded = true
        let body = (this.req.body as ByteArrayStream).getOrThrow()
        for (d in this.mydatas) {
            for (data in d.data) {
                body.write(ByteBufferToArray(data))
            }
        }
        match (this.req.header.get("content-length")) {
            case Some(v) => 
                if (v != body.length.toString()) {
                    throw Http2Exception()
                }
            case None => ()
        }
    }
}
