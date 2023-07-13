package util

public let EMPTY_ARRAY_UINT8: Array<UInt8> = Array<UInt8>()
public let EMPTY_ARRAY_LIST_UINT8: ArrayList<UInt8> = ArrayList<UInt8>()
public let EMPTY_ADDR: SocketAddress = SocketAddress("0.0.0.0", 0)
public func defaultAnyToUnit(any: Any): Unit {}
public func defaultErrorToUnit(any: Any): Unit {}
public func defaultUInt32ToUnit(num: UInt32): Unit {}
public func defaultUInt64ToUnit(num: UInt64): Unit {}
public func defaultInt64ToUnit(num: Int64): Unit {}
public func defaultAnyToBool(it: Any): Bool {
    return false
}
public func defaultUnitToUnit(): Unit {}
public func defaultAnyToGrpcError(it: Any): GrpcError {
    it
    return NULL_ERR
}
public func defaultUInt32ToGrpcError(it: UInt32): GrpcError {
    it
    return NULL_ERR
}

public func defaultByteArrayStreamToUnit(buf: ByteArrayStream): Unit {}

public func defaultServerInHandle(info: String): GrpcError {
    info
    return NULL_ERR
}

public class DEFAULT_MESSAGELITE <: Message {
    protected func m_size(): Int64 { return 0 }
    protected func m_isEmpty(): Bool { return false }
    protected func m_clear(): Unit {}
    public func unpacki(src: BytesReader): Unit {src}
    public func packi(out: BytesWriter): Unit {out}
    public func toString(): String { return "" }
}

public let C_DEFAULT_MESSAGELITE: DEFAULT_MESSAGELITE = DEFAULT_MESSAGELITE()

public func defaultAnyToAnyAndGrpcError(any: Any): (Message, GrpcError) {
    return (C_DEFAULT_MESSAGELITE, NULL_ERR)
}

/* let member HEADER_LEN type is UInt32 */
public let HEADER_LEN: UInt32  = 5

public let EMPTY_MD: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

public let baseContentType: String = "application/grpc"
public let binHdrSuffix: String = "-bin"
public let trailerPrefix: String = "Trailer:"

public let spaceByte: Char = ' '
public let tildeByte: Char = '~'
public let percentByte: Char = '%'

public let minBatchSize: Int64 = 1000

public let EMPTY_TIME: Duration = Duration.nanosecond * 0

public let payloadLen: Int64 = 1
public let sizeLen: Int64    = 4
public let headerLen: Int64  = 5

public let SETTING_LENGTH: Int64 = 6

public let defaultWindowSize: Int32 = 65535

public let initialWindowSizeLen: Int32             = defaultWindowSize // for an RPC
public let initialWindowSize: Int32                = defaultWindowSize // for an RPC
public let infinity: Duration                      = Duration.nanosecond * (Int64.Max)
public let defaultClientKeepaliveTime: Duration    = infinity
public let defaultClientKeepaliveTimeout: Duration = Duration.second * (20)
public let defaultMaxStreamsClient: Int64          = 100
public let defaultMaxConnectionIdle: Duration      = infinity
public let defaultMaxConnectionAge: Duration       = infinity
public let defaultMaxConnectionAgeGrace: Duration  = infinity
public let defaultServerKeepaliveTime: Duration    = Duration.hour * (2)
public let defaultServerKeepaliveTimeout: Duration = Duration.second* (20)
public let defaultKeepalivePolicyMinTime: Duration = Duration.minute*(5)
//The maximum window limit set by the HTTP2 specification.
public let maxWindowSize: Int32 = Int32.Max

//It is the default value of the number of data bytes that can be scheduled before each stream clears some data.
public let defaultWriteQuota: Int64              = 64 * 1024
public let defaultClientMaxHeaderListSize: Int64 = 16 << 20
public let defaultServerMaxHeaderListSize: Int64 = 16 << 20

//Is a string that must be sent by a new connection from the client.
public let clientPrefaceStr: String = "PRI * HTTP/2.0\r\n\r\nSM\r\n\r\n"

public var clientPreface: Array<UInt8> = clientPrefaceStr.toUtf8Array()
/*
 * ErrCodeNo - ErrCodeHTTP11Required -> 0x0 - 0xd
 *     (ErrCodeNo,                 insideInternal),
 *     (ErrCodeProtocol,           insideInternal),
 *     (ErrCodeInternal,           insideInternal),
 *     (ErrCodeFlowControl,        ResourceExhausted),
 *     (ErrCodeSettingsTimeout,    insideInternal),
 *     (ErrCodeStreamClosed,       insideInternal),
 *     (ErrCodeFrameSize,          insideInternal),
 *     (ErrCodeRefusedStream,      Unavailable),
 *     (ErrCodeCancel,             Canceled),
 *     (ErrCodeCompression,        insideInternal),
 *     (ErrCodeConnect,            insideInternal),
 *     (ErrCodeEnhanceYourCalm,    ResourceExhausted),
 *     (ErrCodeInadequateSecurity, PermissionDenied),
 *     (ErrCodeHTTP11Required,     insideInternal)
 */
public var http2ErrConvTab: Array<UInt32> = Array<UInt32>([
    insideInternal,
    insideInternal,
    insideInternal,
    ResourceExhausted,
    insideInternal,
    insideInternal,
    insideInternal,
    Unavailable,
    Canceled,
    insideInternal,
    insideInternal,
    ResourceExhausted,
    PermissionDenied,
    insideInternal
])

//HTTPStatusConvTab is the HTTP status code to gRPC error code conversion table.
public var hTTPStatusConvTab: HashMap<Int64, UInt32> = HashMap<Int64, UInt32>([
    //--400 Bad Request - INTERNAL.
    (HttpStatusCode.STATUS_BAD_REQUEST, insideInternal),
    //--401 Unauthorized  - UNAUTHENTICATED.
    (HttpStatusCode.STATUS_UNAUTHORIZED, Unauthenticated),
    //--403 Forbidden - PERMISSION_DENIED.
    (HttpStatusCode.STATUS_FORBIDDEN, PermissionDenied),
    //--404 Not Found - UNIMPLEMENTED.
    (HttpStatusCode.STATUS_NOT_FOUND, Unimplemented),
    //--429 Too Many Requests - UNAVAILABLE.
    (HttpStatusCode.STATUS_TOO_MANY_REQUESTS, Unavailable),
    //--502 Bad Gateway - UNAVAILABLE.
    (HttpStatusCode.STATUS_BAD_GATEWAY, Unavailable),
    //--503 Service Unavailable - UNAVAILABLE.
    (HttpStatusCode.STATUS_SERVICE_UNAVAILABLE, Unavailable),
    //--504 Gateway timeout - UNAVAILABLE.
    (HttpStatusCode.STATUS_GATEWAY_TIMEOUT, Unavailable)
])

/*
 * Generates a full content type using the given subtype.
 * ContentSubtype is assumed to be lowercase.
 */
public func contentType(contentSubtype: String): String {
    if (contentSubtype.isEmpty()) {
        return baseContentType
    }
    return baseContentType + "+" + contentSubtype
}

public class EmptyResponseWriteStream <: ResponseWriteStream {
    public func header(): Header{ return Header() }
    public func write(buf: Array<UInt8>): Unit {buf}
    public func writeStatusCode(statusCode: Int64): Unit {statusCode}
    public func flush(): Unit {}
}
