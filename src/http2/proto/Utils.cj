/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the utils.
 */

package http2.proto

from encoding import base64.*
from std import convert.*

let RUNESELF: UInt32  = 0x80
let NSMALLS: Int64 = 100
let digits: String = "0123456789abcdefghijklmnopqrstuvwxyz"

let EMPTY_ARRAY: Array<UInt8> = Array<UInt8>()

let SMALLS_STR: String = "00010203040506070809101112131415161718192021222324252627282930313233343536373839404142434445464748495051525354555657585960616263646566676869707172737475767778798081828384858687888990919293949596979899"
let SMALLS_STRING: Array<Char> = SMALLS_STR.toCharArray()

let a: Array<UInt8> = Array<UInt8>(64 + 1, item: 0) // +1 for sign of 64bit value in base 2

func writeHeadersFrame(streamID: Int64, chunk: Array<UInt8>, endStream: Bool, endHeaders: Bool, padLength: Int64): HeadersFrame {
    var flags: Int64 = 0
    if (padLength != 0) {
        flags |= HeadersFrame.PADDED
    }
    if (endStream) {
        flags |= HeaderFrame.END_STREAM
    }
    if (endHeaders) {
        flags |= HeaderFrame.END_HEADERS
    }
    return HeadersFrame(Int64(streamID), flags, [ByteBuffer.wrap(chunk)], padLength)
}

func writeDataPadded(streamID: Int64, endStream: Bool, chunk: Array<UInt8>, padLength: Int64): DataFrame {
    var flags: Int64 = 0
    if (endStream) {
        flags |= DataFrame.END_STREAM
    }
    if (padLength != 0) {
        flags |= DataFrame.PADDED
    }
    return DataFrame(Int64(streamID), flags, [ByteBuffer.wrap(chunk)], padLength)
}

func writeContinuation(streamID: Int64, endHeaders: Bool, headerBlockFragment: Array<UInt8>): ContinuationFrame {
    if (endHeaders) {
        return ContinuationFrame(Int64(streamID), ContinuationFrame.END_HEADERS, [ByteBuffer.wrap(headerBlockFragment)])
    }
    return ContinuationFrame(Int64(streamID), 0, [ByteBuffer.wrap(headerBlockFragment)])
}

// Itoa is equivalent to FormatInt(int64(i), 10).
func itoa(num: Int64): String {
    return formatInt(num, 10)
}

// FormatInt returns the string representation of i in the given base,
// for 2 <= base <= 36. The result uses the lower-case letters 'a' to 'z'
// for digit values >= 10.
func formatInt(num: Int64, base: Int64): String {
    if (0 <= num && num < NSMALLS && base == 10) {
        return small(num)
    }
    return formatBits(UInt64(num), base, num < 0, false)
}

// small returns the string for an i with 0 <= i < nSmalls.
func small(num: Int64): String {
    if (num < 10) {
        return digits.substring(num, 1)
    }
    return SMALLS_STR.substring(num * 2, 2)
}

func formatBits(num: UInt64, base: Int64, neg: Bool, append_: Bool): String {
    if (base < 2 || base > digits.size) {
        throw Exception("strconv: illegal AppendInt/FormatInt base")
    }
    // 2 <= base && base <= digits.size()
    var i: Int64 = a.size
    var u: UInt64 = num
    if (neg) {
        u = -u
    }
    if (base == 10) {
        var us: UInt64 = u
        while (us >= 100) {
            let isu: Int64 = Int64(us % 100 * 2)
            us /= 100
            i -= 2
            a[i + 1] = UInt8(UInt32(SMALLS_STRING[isu + 1]))
            a[i] = UInt8(UInt32(SMALLS_STRING[isu]))
        }

        // us < 100
        let ius: Int64 = Int64(us * 2)
        i--
        a[i] = UInt8(UInt32(SMALLS_STRING[ius + 1]))
        if (us >= 10) {
            i--
            a[i] = UInt8(UInt32(SMALLS_STRING[ius]))
        }
    }
    // add sign, if any
    if (neg) {
        i--
        a[i] = UInt8(UInt32('-'))
    }
    if (append_) {
        return ""
    }
    return String.fromUtf8(a[i .. a.size])
}

func shouldSendReqContentLength(method: String, contentLength: Int64): Bool {
    if (contentLength > 0) {
        return true
    }
    if (contentLength < 0) {
        return false
    }
    if (method.equals("POST") || method.equals("PUT") || method.equals("PATCH")) {
        return true
    }
    return false
}

func validPseudoPath(str: String): Bool {
    return (str.size > 0 && str[0] == '/') || str.equals("*")
}

//(string, error) => (String, String)
func punycodeHostPort(str: String): (String, String) {
    if (isASCII(str)) {
        return (str, "")
    }

    var (host, port, err): (String, String, String) = splitHostPort(str)
    if (!err.isEmpty()) {
        host = str
        port = ""
    }
    if (port.isEmpty()) {
        return (host, "")
    }
    return (joinHostPort(host, port), "")
}

func isASCII(str: String): Bool {
    for (c in str) {
        if (UInt32(c) >= RUNESELF) {
            return false
        }
    }
    return true
}

/* For example, the canonical key for "accept-encoding" is "Accept-Encoding". */
func canonicalHeaderKey(str: String): String {
    return canonicalMIMEHeaderKey(str)
}

/*
 * [
 *         '!', '#', '$', '%', '&', '\'', '*', '+', '-', '.',
 *         '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
 *         'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
 *         '^', '_', '`',
 *         'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z',
 *         '|', '~'
 * ]
 */
var isTokenTable: Array<Bool> = [
    false,
    false, false, false, false, false, false, false, false, false, false,
    false, false, false, false, false, false, false, false, false, false,
    false, false, false, false, false, false, false, false, false, false,
    false, false,
    true, false, true, true, true, true, true, false,
    false, true, true, false, true, true, false,
    true, true, true, true, true, true, true, true, true, true,
    false, false, false, false, false, false, false,
    true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true,
    false, false, false, true, true, true,
    true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true,
    false, true, false, true, false
]
let IS_TOKEN_TABLE_SIZE: Int64 = 127

func validHeaderFieldName(str: String): Bool {
    if (str.size == 0) {
        return false
    }
    for (c in str) {
        if (!validHeaderFieldByte(c)) {
            return false
        }
    }
    return true
}

let badTrailer: Array<String> = [
    "Authorization",
    "Cache-Control",
    "Connection",
    "Content-Encoding",
    "Content-Length",
    "Content-Range",
    "Content-Type",
    "Expect",
    "Host",
    "Keep-Alive",
    "Max-Forwards",
    "Pragma",
    "Proxy-Authenticate",
    "Proxy-Authorization",
    "Proxy-Connection",
    "Range",
    "Realm",
    "Te",
    "Trailer",
    "Transfer-Encoding",
    "Www-Authenticate"
]

/* Whether the report name is a valid title field name to be displayed in the trailer. */
func validTrailerHeader(key: String): Bool {
    let name: String = canonicalMIMEHeaderKey(key)
    return !(name.startsWith("If-") || badTrailer.contains(name))
}

func validHeaderFieldByte(c: Char): Bool {
    let index: Int64 = Int64(UInt32(c))
    return index > 0 && index < 0x7f && isTokenTable[index]
}

func canonicalMIMEHeaderKey(str: String): String {
    var charArray: Array<Char> = str.toCharArray()
    var upper: Bool = true
    for (index in 0..charArray.size) {
        let c = charArray[index]
        if (!validHeaderFieldByte(c)) {
            return str
        }
        // Capitalize the first letter after the first letter and -, and lower case the rest. No other processing is required
        if (upper && 'a' <= c && c <= 'z') {
            charArray[index] = upperChar(c)
        }
        if (!upper && 'A' <= c && c <= 'Z') {
            charArray[index] = lowerChar(c)
        }
        upper = (c == '-')
    }
    return String(charArray)
}

func validHeaderFieldValue(str: String): Bool {
    for (c in str where (c < ' ' || UInt32(c) == 0x7f) && !(c == ' ' || c == '\t')) {
        return false
    }
    return true
}

//schema://host[:port#]/path/.../[?query-string][#anchor]
//return type：(host, port, err): (String, String, String)
let missingPort: String   = "missing port in address"
let tooManyColons: String = "too many colons in address"
func splitHostPort(hostport: String): (String, String, String) {
    var j: Int64 = 0
    var k: Int64 = 0
    var host: String = ""
    let lastColonIndex: Int64 = hostport.lastIndexOf(':') ?? -1 //schema://host[:port#]/path/.../[?query-string][#anchor]
    if (lastColonIndex < 0) {
        return (hostport, "", missingPort)
    }
    if (hostport[0] == '[') {
        let end: Int64 = hostport.indexOf(']') ?? -1 // The first "]" should precede the last ":"
        if (end < 0) {
            return (hostport, "", "missing ']' in address")
        }
        let colonNum: Int64 = end + 1
        if (colonNum != lastColonIndex && colonNum == hostport.size) {
            return (hostport, "", missingPort)
        } else if (colonNum != lastColonIndex && hostport[end + 1] == ':') {
            return (hostport, "", tooManyColons) // "]" is not followed by the last colon.
        } else if (colonNum != lastColonIndex) {
            return (hostport, "", missingPort) // ']' is not followed by a colon
        }
        host = hostport[1..end]
        j = 1
        k = end + 1
    } else {
        host = hostport[0..lastColonIndex]
        if ((hostport.indexOf(':') ?? -1) >= 0) {
            return (hostport, "", tooManyColons)
        }
    }
    let num: Int64 = hostport.size
    if ((hostport[j..num].indexOf('[') ?? -1) >= 0) {
        return (hostport, "", "unexpected '[' in address")
    }
    if ((hostport[k..num].indexOf(']') ?? -1) >= 0) {
        return (hostport, "", "unexpected ']' in address")
    }
    return (host, hostport[lastColonIndex + 1..num], "")
}

func joinHostPort(host: String, port: String): String {
    /* handle according to IPv6 if host has colons.*/
    if (host.contains(':')) {
        return "[${host}]:${port}"
    }
    return "${host}:${port}"
}


func asciiEqualFold(str: String, src: String): Bool {
    if (str.size != src.size) {
        return false
    }
    return str.toAsciiLower().equals(src)
}

/* If s is ASCII and printable, the lowercase version of S is returned, regardless of whether it is ASCII and printable.
 * (lower string, ok bool) => (String, Bool)
 */
func asciiToLower(str: String): (String, Bool) {
    if (!isASCIIPrint(str.toCharArray())) {
        return ("", false)
    }
    return (str.toAsciiLower(), true)
}

func isASCIIPrint(chars: Array<Char>): Bool {
    for (c in 0..chars.size) {
        if (chars[c] < ' ' || chars[c] > '~') {
            return false
        }
    }
    return true
}

/* lower returns the ASCII lowercase version of b. */
func lowerChar(b: Char): Char {
    if ('A' <= b && b <= 'Z') {
        return Char(UInt32(b) + 32)
    }
    return b
}

func upperChar(b: Char): Char {
    if ('a' <= b && b <= 'z') {
        return Char(UInt32(b) - 32)
    }
    return b
}

func getHeaderSize(header: Header): Int64 {
    let arr: Iterable<(String, ArrayList<String>)> = header.iterator()
    var num: Int64 = 0
    for((k,v) in arr) {
        num++
    }
    return num
}

/*
 * Base64url encoding process:
 *     1. Plaintext is encrypted using Base64
 *     2. The following coding is performed on the basis of Base64:
 *         - Remove trailing '='
 *         - Replace "+" with "-"
 *         - Replace "/" with "/"
 */
func base64UrlEncode(bytes: Array<UInt8>): String {
    return toBase64String(bytes).split('=')[0].replace('+', '-').replace('/', '_')
}

/*
 * Base64url decoding process:
 *     1. Decode the base64url encoding as follows:
 *         - Replace "-" with "+"
 *         - Put "\u" Replace with "/"
 *         - (Calculate base64url encoding length)%4
 *             - The result is 0, do not process
 *             - The result is 2, and "= =" is added to the string
 *             - The result is 3, and "=" is added to the string
 *     2. Decode ciphertext with Base64 to obtain original plaintext
 */
func base64UrlDecode(b64Url: String): Array<UInt8> {
    var b64 = b64Url.replace('-', '+').replace('_', '/')
    match (b64.size % 4) {
        case 3 => b64 += "="
        case 2 => b64 += "=="
        case 0 => ()
        case _ => throw NoneValueException("fail")
    }
    return fromBase64String(b64).getOrThrow()
}

/* Reports whether the given response status code allows the body */
func bodyAllowedForStatus(status: Int64): Bool {
    return !((status >= 100 && status <= 199) || status == 204 || status == 304)
}

/* Encode the HTTP header. If the key is not zero, then (k, h[k]) is encoded only when k is in the key. */

func validWireHeaderFieldName(v: String): Bool {
    if (v.isEmpty()) {
        return false
    }
    for (r in v) {
        if (!(Int64(UInt32(r)) < isTokenTable.size && isTokenTable[Int64(UInt32(r))])) {
            return false
        }
        if ('A' <= r && r <= 'Z') {
            return false
        }
    }
    return true
}

let commonHeader: HashMap<String, String> = HashMap<String, String>([
        ("Accept", "accept"), 
        ("Accept-Charset", "accept-charset"), 
        ("Accept-Encoding", "accept-encoding"), 
        ("Accept-Language", "accept-language"), 
        ("Accept-Ranges", "accept-ranges"), 
        ("Age", "age"), 
        ("Access-Control-Allow-Origin", "access-control-allow-origin"), 
        ("Allow", "allow"), 
        ("Authorization", "authorization"), 
        ("Cache-Control", "cache-control"), 
        ("Content-Disposition", "content-disposition"), 
        ("Content-Encoding", "content-encoding"), 
        ("Content-Language", "content-language"), 
        ("Content-Length", "content-length"), 
        ("Content-Location", "content-location"), 
        ("Content-Range", "content-range"), 
        ("Content-Type", "content-type"), 
        ("Cookie", "cookie"), 
        ("Date", "date"), 
        ("Etag", "etag"), 
        ("Expect", "expect"), 
        ("Expires", "expires"), 
        ("From", "from"), 
        ("Host", "host"), 
        ("If-Match", "if-match"), 
        ("If-Modified-Since", "if-modified-since"), 
        ("If-None-Match", "if-none-match"), 
        ("If-Unmodified-Since", "if-unmodified-since"), 
        ("Last-Modified", "last-modified"), 
        ("Link", "link"), 
        ("Location", "location"), 
        ("Max-Forwards", "max-forwards"), 
        ("Proxy-Authenticate", "proxy-authenticate"), 
        ("Proxy-Authorization", "proxy-authorization"), 
        ("Range", "range"), 
        ("Referer", "referer"), 
        ("Refresh", "refresh"), 
        ("Retry-After", "retry-after"), 
        ("Server", "server"), 
        ("Set-Cookie", "set-cookie"), 
        ("Strict-Transport-Security", "strict-transport-security"), 
        ("Trailer", "trailer"), 
        ("Transfer-Encoding", "transfer-encoding"), 
        ("User-Agent", "user-agent"), 
        ("Vary", "vary"), 
        ("Via", "via"), 
        ("Www-Authenticate", "www-authenticate")
    ])

func lowerHeader(v: String): (String, Bool) {
    match (commonHeader.get(v)) {
        case Some(v) => return (v, true)
        case None => return asciiToLower(v)
    }
}

func httpCodeString(code: Int64): String {
    if (code == 200) {
        return "200"
    } else if (code == 404) {
        return "404"
    } else {
        return "404"
    }
}

/*
 * Returns the given permission (host /ip or host: port /ip: port) and returns host: port. If necessary, add port 443.
 * (scheme: String, authority: String) => req.URL.Scheme, req.URL.Host
 */
func authorityAddr(scheme: String, authority: String): String {
    var (host, port, err): (String, String, String) = splitHostPort(authority)
    if (!err.isEmpty()) {
        port = "443"
        if (scheme.equals("http")) {
            port = "80"
        }
        host = authority
    }
    /* IPv6 address text, no port: */
    if (host.startsWith("[") && host.endsWith("]")) {
        return host + ":" + port
    }
    return joinHostPort(host, port)
}


