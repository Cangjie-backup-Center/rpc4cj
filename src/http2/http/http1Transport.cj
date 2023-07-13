/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the RoundTripper class.
 */

package http2.http

let readLength: Int64 = 4096


public let DEFAULT_PROTOCOL_PORT = HashMap<String, String>(
    [("http", "80"),("https", "443"),("socks5", "1080")]
)

public interface H1RoundTripper {
    func roundTrip(req: Request): H1Response
}

/**
 * The class is Transport inherited from RoundTripper
 * @author liyanqing14
 * @since 0.29.3
 */
public open class Transport <: H1RoundTripper {
    protected var proxy: Option<(Request) -> URL> = Option<(Request) -> URL>.None

    public var tlsHandshakeTimeout: Duration = Duration.second

    protected var maxIdleConns: Int64 = 0

    protected var idleConnTimeout: Duration = Duration.second

    protected var expectContinueTimeout: Duration = Duration.second

    protected var forceAttemptHTTP2: Bool = false

    protected var overtime: DateTime = DateTime.now()

    protected var clientOverTimeDur: Option<Duration> = None

    private var reader: HttpReader

    protected init(reader: HttpReader) {
        this.reader = reader
    }

    /**
     * The Function is getDefault
     *
     * @return Type of Transport
     * @since 0.29.3
     */
    public static func getDefault(reader: HttpReader): Transport {
        var defaultTransport = Transport(reader)
        defaultTransport.proxy = Option<(Request) -> URL>.None
        defaultTransport.forceAttemptHTTP2 = true
        defaultTransport.maxIdleConns = 100
        defaultTransport.idleConnTimeout = Duration.second*(90)
        defaultTransport.tlsHandshakeTimeout = Duration.second*(10)
        defaultTransport.expectContinueTimeout = Duration.second*(1)
        return defaultTransport
    }

    /**
     * The Function is roundTrip
     *
     * @param req of Request
     *
     * @return Type of Response
     * @since 0.29.3
     */
    public open func roundTrip(req: Request): H1Response {
        var scheme = req.url.scheme
        var isHTTP: Bool = scheme == "http" || scheme == "https"
        if (isHTTP) {
            try {
                req.header.checkHeaderNameVal()
            } catch(e: Exception) {
                return H1Response()
            }
        }
        if (!isHTTP) {
            throw HttpException("unsupported protocol scheme ${scheme}")
        }
        if (!validMethod(req.method.toString())) {
            throw HttpException("net/http: invalid method ${req.method.toString()}")
        }
        if (req.url.hostName == "") {
            throw HttpException("http: no Host in request URL")
        }
        try {
            if (let None = conn(req)) {
                return H1Response()
            } else {
                return conn(req).getOrThrow()
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return H1Response()
    }

    /**
     * The Function is validMethod
     *
     * @param method of String
     *
     * @return Type of Bool
     * @since 0.29.3
     */
    public static func validMethod(method: String): Bool {
        // return method.size() > 0 && indexFunc(method, isNotToken(0)) == -1
        return true
    }

    private func requiresHTTP1(r: Request): Bool {
        var con = match (r.header.get("Connection")) {
            case Some(x) => x
            case None => ""
        }
        var upgrade = match (r.header.get("Upgrade")) {
            case Some(x) => x
            case None => ""
        }
        // return TransferWriter.hasToken(con, "upgrade") && upgrade.toLower().equals("websocket")
        return true
    }

    private func canonicalAddrs(url: URL): String {
        var addr: String = url.hostName+":"+url.port
        var vRes: (String, String) = idnaASCII(addr)
        if (vRes[1] == "") {
            addr = vRes[0]
        }
        var port: String = url.port
        if (port == "") {
            port = DEFAULT_PROTOCOL_PORT[url.scheme]
        }
        return joinHostPort(addr, port)
    }

    /**
     * The Function is joinHostPort
     *
     * @param host of String
     * @param port of String
     *
     * @return Type of String
     * @since 0.29.3
     */
    public func joinHostPort(host: String, port: String): String {
        var res = match (host.indexOf(":")) {
            case Some(x) => x
            case None => -1
        }
        if (res >= 0) {
            return "[ ${host} ]: ${port}"
        }
        return "${host} : ${port}"
    }

    /**
     * The Function is idnaASCII
     *
     * @param v of String
     *
     * @return Type of (String, String)
     * @since 0.29.3
     */
    public func idnaASCII(v: String): (String, String) {
        if (isASCII(v)) {
            return (v, "")
        }
        return toASCII(v)
    }

    /**
     * The Function is toASCII
     *
     * @param s of String
     *
     * @return Type of (String, String)
     * @since 0.29.3
     */
    public func toASCII(s: String): (String, String) {
        if (isASCII(s)) {
            return (s, "")
        }
        let labels = s.split(".")
        var output = StringBuilder("")
        for (i in 0..labels.size) {
            var label = labels[i]
            if (i != 0) {
                output.append('.')
            }
            if (!isASCII(label)) {
                let res = encode("xn--", label)
                if (!res[1].isEmpty()) {
                    return ("", res[1])
                }
                output.append(res[0])
            } else {
                output.append(label)
            }
        }
        return (output.toString(), "")
    }

    private func encode(prefix: String, s: String): (String, String) {
        var (output, b, remaining, delta, n, bias) = (StringBuilder(), 0, 0, 0, 128, 72)
        output.append(prefix)
        for (i in 0..s.size where UInt32(s[i]) < 0x80 ) {
            output.append(s[i])
            b++
        }
        remaining = s.size - b
        var ft = b
        if (b > 0) { output.append('-') }
        while (remaining != 0) {
            var m = Int64(0x7fffffff)
            for (i in 0..s.size where m > Int64(UInt32(s[i])) && Int64(UInt32(s[i])) >= n) {
                m = Int64(UInt32(s[i]))
            }
            delta += (m -n) * (ft +1)
            if (delta < 0) { return ("", "cookjar: invalid label"+s) }
            n = m
            for (i in 0..s.size) {
                var v = Int64(UInt32(s[i]))
                if (v < n) {
                    delta++
                    if (delta < 0) { return ("", "cookjar: invalid label"+s) }
                    continue
                }
                if (v > n) { continue }
                var (q, k, t) = (delta, 36, 36 - bias)
                while (q >= t) {
                    if (t < 1) {
                        t = 1
                    } else if (t > 26) {
                        t = 26
                    }
                    output.append(encodeDigit(t + (q - t) % (36 - t)))
                    q = (q - t) / (36 -t)
                    k += 36
                }
                output.append(encodeDigit(q))
                bias = adaptcj(delta, ft + 1, b == ft)
                remaining--
                delta = 0
                ft++
            }
            n++
            delta++
        }
        return (output.toString(), "")
    }

    private func adaptcj(d: Int64, n: Int64, flag: Bool) : Int64 {
        var delta = d
        if (flag) {
            delta /= 700
        } else {
            delta /= 2
        }
        delta += delta / n
        var k = 0
        while (delta > ((36 - 1) * 26) / 2) {
            delta /= 36 -1
            k += 36
        }
        return k + 36 * delta / (delta + 38)
    }

    private func encodeDigit (digit: Int64) : Char {
        if (0< digit && digit < 26) {
            return Char(UInt32(digit) + UInt32(UInt32('a')))
        } else if (26 < digit && digit < 36) {
            return Char(UInt32(digit + Int64(UInt32('0'))- 26))
        } else {
            throw Exception("encodeDigit error")
        }
    }

    private func isASCII(s: String): Bool {
        for (temp in s) {
            if (Int64(UInt32(temp)) >= Int64(0x80)) {
                return false
            }
        }
        return true
    }

    /**
     * The Function is setClientOverTimeDur
     *
     * @param durTime of Option<Duration>, and the Default value is None
     * @since 0.29.3
     */
    public func setClientOverTimeDur(durTime!: Option<Duration> = None) {
        this.clientOverTimeDur = durTime
    }

    private func conn(request: Request): Option<H1Response> {
        let socket = this.reader.getSocket()
        try {
            match(socket.sockClient) {
                case SocketC(socketConn) => request.copyTo(socketConn)
                case TlsC(tlsConn) => request.copyTo(tlsConn)
            }
        } catch (e: Exception) {
            socket.close()
            return None
        }
        this.reader.clientRun(request)
        this.reader.close()
        if (!this.reader.isReadEnd()) {
            return None
        }
        var (startLine, header, body, allData): (String, Header, ByteArrayStream, ByteArrayStream) = this.reader.getData()
        var startList = startLine.split(' ', 3)
        var proto: String = ""
        var status: String = ""
        var statusCode: Int64 = 200
        if (startList.size == 3) {
            proto = startList[0]
            status = startList[1] + " " + startList[2]
            statusCode = match (Int64.tryParse(startList[1])) {
                case Some(x) => x
                case None => throw HttpException("statuscode is invalid")
            }
        } else if (startList.size == 2) {
            proto = startList[0]
            status = startList[1]
            statusCode = match (Int64.tryParse(startList[1])) {
                case Some(x) => x
                case None => throw HttpException("statuscode is invalid")
            }
        } else {
            throw HttpException("start line is invalid")
        }

        var protoMajor: Int64 = request.protoMajor
        var protoMinor: Int64 = request.protoMajor
        let contentLengthStr = header.get("Content-Length") ?? "-1"
        var contentLength: Int64 = Int64.parse(contentLengthStr.trim())
        var trailer: Header = Header()
        var resp = H1Response(proto, statusCode, header, trailer, body, allData, 1, 1, contentLength)
        resp.transferEncoding = request.transferEncoding.toArray()
        resp.request = request
        return Some(resp)
    }
}

let CRLF_CRLF: Array<Byte> = b"\r\n\r\n"
let CRLF: Array<Byte> = b"\r\n"
let SP = b" "
let TRIM_BYTE: Array<Byte> = SP

/**
 * The Function is toArray
 *
 * @param a of Array<UInt8>
 *
 * @return Type of Array<Char>
 * @since 0.29.3
 */
public func toArray(a: Array<UInt8>) : Array<Char> {
    var buf2 = Array<Char>(a.size, item: '\0')
    for (i in 0..buf2.size) {
        buf2[i] = Char(UInt32(a[i]))
    }
    return buf2
}

/**
 * The Function is toArray
 *
 * @param a of Array<Char>
 *
 * @return Type of Array<UInt8>
 * @since 0.29.3
 */
public func toArray(a: Array<Char>) : Array<UInt8> {
    var buf2 = Array<UInt8>(a.size, item: 0)
    for (i in 0..buf2.size) {
        buf2[i] = UInt8(UInt32(a[i]))
    }
    return buf2
}

/**
 * The Function is toArray
 *
 * @param a of ArrayList<String>
 *
 * @return Type of Array<String>
 * @since 0.29.3
 */
public func toArray(a: ArrayList<String>) : Array<String> {
    return Array<String> (a.size, {i => a[i]})
}


