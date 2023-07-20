/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the H1Response class.
 */

package http2.http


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
        return this.stream.isEmpty()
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
    public var statusCode: Int64 = 0
    public var proto: String = ""
    public var header: Header = Header()
    public var trailer: Header = Header()
    protected var body_: SyncByteArrayStream = SyncByteArrayStream(1024)
    public prop body: InputStream {
        get() { this.body_ }
    }
    public var allData: ByteArrayStream = ByteArrayStream(0)

    public var protoMajor: Int64 = 0
    public var protoMinor: Int64 = 0
    public var transferEncoding: Array<String> = Array<String>()

    private var req: ?Request = None
    public mut prop request: Request {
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

    public init(h1resp: Response) {
        this.status = h1resp.status
        this.statusCode = h1resp.statusCode
        this.proto = h1resp.proto
        this.protoMajor = h1resp.protoMajor
        this.protoMinor = h1resp.protoMinor
        this.header = h1resp.header
        this.contentLength = h1resp.contentLength
        this.transferEncoding = h1resp.transferEncoding
        this.trailer = h1resp.trailer
        this.req = h1resp.request
        this.close = h1resp.close
        this.uncompressed = h1resp.uncompressed
        this.isFormat = h1resp.isFormat
        match (h1resp.body) {
            case byteStr: SyncByteArrayStream => this.body_ = byteStr
            case _ => ()
        }
        
    }

    public init(proto: String, statusCode: Int64, header: Header,
                    trailer: Header, body: InputStream, allData: ByteArrayStream, 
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

    public func cookies(): Array<Cookie> {
        return readSetCookies(this.header)
    }

    public func location(): URL {
        var lv = match (this.header.get("Location")) {
            case Some(x) => x
            case None => throw Exception("no location")
        }
        var resUlr = URL.parse(lv)
        return resUlr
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

func trimCookies(cookies: Array<Cookie>): Array<Cookie> {
    var buffer: ArrayList<Cookie> = ArrayList<Cookie>()
    for (temp in cookies) {
        if (!temp.toString().isEmpty()) {
            buffer.append(temp)
        }
    }
    return Array<Cookie>(buffer)
}

func readSetCookies(h: Header): Array<Cookie> {
    var cookieCountBuffer = ArrayList<String>()
    var cookieCount = 0
    try {
        cookieCountBuffer = h.getAll("Set-Cookie")
        cookieCount = cookieCountBuffer.size
    } catch (e: Exception) {
        return Array<Cookie>(0, {_ => Cookie()})
    }
    var cookies = Array<Cookie>(cookieCount, {_ => Cookie()})
    for (line in h.getAll("Set-Cookie") ) {
        var parts = line.trim().split(";")
        if ( parts.size == 1 && parts[0] == "") {
            continue
        }
        parts.set(0,parts[0].trim())
        var jm = parts[0].indexOf("=")
        var j = match ( jm ) {
            case Some(x) => x
            case None => -1
        }
        if (j < 0) {
            continue
        }
        var name = parts[0].substring(0,j)
        var value = parts[0].substring(j+1)
        if (!isCookieNameValid(name)) {
            continue
        }
        var valuehe = parseCookieValue(value, true)
        value = valuehe[0]
        if ( !valuehe[1] ){
            continue
        }
        var c = Cookie(name,value,raw: line)
        doCookieSplit(parts, c)
        var buffer: ArrayList<Cookie> = ArrayList<Cookie>(cookies)
        buffer.append(c)
        cookies = Array<Cookie>(buffer)
    }
    return trimCookies(cookies)
}


func doCookieSplit (parts: Array<String>, c: Cookie) {
    for (i in 1..parts.size) {
        parts.set(i,parts[i].trim())
        if (parts.size == 0) { continue }
        var (lowerAttr, val) = doFilterString(parts, i)
        var valhe = parseCookieValue(val, false)
        val = valhe[0]
        if (!valhe[1]) {
            var buffer: ArrayList<String> = ArrayList<String>(c.unparsed)
            buffer.append(parts[i])
            c.unparsed = Array<String>(buffer)
            continue
        }
        match (lowerAttr) {
            case "samesite" =>
                match (val.toLower()) {
                    case "lax" => c.sameSite = SameSite.Lax
                    case "strict" => c.sameSite = SameSite.Strict
                    case "none" => c.sameSite = SameSite.None
                    case _ => c.sameSite = SameSite.Default
                }
                continue
            case "secure" => c.secure = true
                continue
            case "httponly" => c.httpOnly = true
                continue
            case "domain" => c.domain = val
                continue
            case "max-age" => var secs = Int64.tryParse(val) ?? 0
                if (secs != 0 && UInt8(UInt32(val[0])) == UInt8(UInt32('0'))) { break }
                if (secs <= 0) { secs = -1 }
                c.maxAge = secs
                continue
            case "expires" => c.rawExpires = val
                try {
                    c.expires = DateTime.parse(val, FormatStyle.RFC1123.value())
                    continue
                } catch(e: Exception) {
                    c.expires = DateTime.of(year: 0,month: Month.January,dayOfMonth: 0,timeZone: TimeZone.UTC)
                    //DateTime.of(year: 1,month: Month.January,dayOfMonth: 1,timeZone: TimeZone.UTC)
                    break
                }
            case "path" => c.path = val
                continue
            case _ => ()
        }
        var buffer: ArrayList<String> = ArrayList<String>(c.unparsed)
        buffer.append(parts[i])
        c.unparsed = Array<String>(buffer)
    }
}

func doFilterString (parts: Array<String>, i: Int64): (String, String) {
    var attr = parts[i]
    var val = ""
    var jd = attr.indexOf("=")
    var j = match ( jd ) {
        case Some(x) => x
        case None => -1
    }
    if (j >= 0) {
        var yarr = attr
        attr = attr.substring(0,j)
        val = yarr.substring(j+1)
    }
    return (attr.toLower(), val)
}


func isCookieNameValid(str: String): Bool {
    if (str.equals("")) {
        return false
    }
    return indexFunc(str) < 0
}

func parseCookieValue(raw: String, flag: Bool): (String, Bool) {
    var str = raw
    if (flag && str.size > 1 && str[0] == '\"' && str[str.size - 1] == '"') {
        str = str.substring(1, str.size - 1)
    }
    for (i in str) {
        if (!validCookieValueByte(i)) {
            return ("", false)
        }
    }
    return (str, true)
}

func validCookieValueByte(c: Char): Bool {
    return 0x20 <= UInt32(c) && UInt32(c) < 0x7f && c !='\"' && c !=';' && c !='\\'
}
