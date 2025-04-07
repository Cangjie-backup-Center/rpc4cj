/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the H1Response class.
 */

package rpc4cj.http2.http


public class SyncByteArrayStream <: InputStream & OutputStream {
    private let lock :ReentrantMutex = ReentrantMutex()
    private let stream: ByteArrayStream
    public init(stream: ByteArrayStream) {
        this.stream = stream
    }
    public init() {
        this.stream =ByteArrayStream()
    }
    public init(size: Int64) {
        this.stream =ByteArrayStream(size)
    }
    public prop length: Int64 {
        get() {
            return this.stream.length
        }
    }
    public func capacity(): Int64 {
        return this.stream.capacity()
    }
    public func isEmpty(): Bool {
        return this.stream.remainLength == 0
    }

    public func clone(): SyncByteArrayStream {
        return SyncByteArrayStream(this.stream)
    }
    public func bytes(): Array<Byte> {
        return this.stream.bytes()
    }

    public func readToEnd(): Array<Byte> {
        synchronized(lock) {
            return this.stream.readToEnd()
        }
    }
    public func copyTo(output: OutputStream): Unit {
        synchronized(lock) {
            return this.stream.copyTo(output)
        }
    }
    public func read(buffer: Array<Byte>): Int64 {
        synchronized(lock) {
            return this.stream.read(buffer)
        }
    }
    public func write(buffer: Array<Byte>): Unit  {
        synchronized(lock) {
            return this.stream.write(buffer)
        }
    }
}

public class H1Response {
    public var status: String = ""
    public var statusCode: UInt16 = 0
    public var proto: String = ""
    public var header: HttpHeaders = HttpHeaders()
    public var trailer: HttpHeaders = HttpHeaders()
    protected var body_: SyncByteArrayStream = SyncByteArrayStream(1024)
    public prop body: InputStream {
        get() { this.body_ }
    }
    public var allData: ByteArrayStream = ByteArrayStream(0)

    public var protoMajor: Int64 = 0
    public var protoMinor: Int64 = 0
    public var transferEncoding: Array<String> = Array<String>()

    private var req: ?HttpRequest = None
    public mut prop request: HttpRequest {
        get() { 
            return this.req.getOrThrow()
        }
        set(value) {
            this.req = value
        }
    }
    public var close: Bool = false
    public var uncompressed: Bool = false
    public var contentLength: Int64 = 0
    public var isFormat: Bool = false


    public init() {}

    public init(proto: String, statusCode: UInt16, header: HttpHeaders,
                    trailer: HttpHeaders, body: InputStream, allData: ByteArrayStream, 
                    protoMajor: Int64, protoMinor: Int64, contentLength: Int64) {
        this.proto = proto
        this.status = "${statusCode} ${STATUS_TEXT[statusCode]}"
        this.statusCode = statusCode
        this.header = header
        this.trailer = trailer
        this.body_ = (body as SyncByteArrayStream).getOrThrow()
        this.allData = allData
        this.protoMajor = protoMajor
        this.protoMinor = protoMinor
        this.contentLength = contentLength
    }

    public func isClosed(): Bool {
        return this.close
    }

    public func isUncompressed(): Bool {
        return this.uncompressed
    }

    public func location(): URL {
        var lv: ArrayList<String> = collectArrayList<String>(this.header.get("Location"))
        if (lv.size <= 0) {
            throw Exception("no location")
        }
        return URL.parse(lv[0])
    }

    public func protoAtLeast(major: Int64, minor: Int64): Bool {
        return this.protoMajor > major || ( this.protoMajor == major && this.protoMinor >= minor)
    }

    public func copyTo(output: OutputStream): Unit {
        this.body_.copyTo(output)
    }

    public func readToEnd(): Array<Byte> {
        return this.body_.readToEnd()
    }

    public func readTextToEnd(): String {
        var str = String.fromUtf8(this.body_.bytes())
        return str
    }
}
