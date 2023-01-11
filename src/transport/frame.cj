
package transport

/**
 * All frames contain a 9 byte frame header + different body sizes.
 * The structure of the body varies depending on the type of frame.
 *
 * +-----------+-----------+-----------+
 * |            length(24)             |
 * +-----------+-----------+-----------+
 * | types(8)  |  flags(8) |
 * +-----------+-----------+-----------+-----------+
 * |R|          StreamID(31)                       |
 * +-----------+-----------+-----------+-----------+
 * |            frame payload                   ...
 * +-----------+-----------+-----------+-----------+
 * | DATA | HEADERS
 * | PRIORITY | RST_STREAM
 * | SETTINGS | PUSH_PROMISE
 * | PING | GOAWAY
 * | WINDOW_UPDATE | CONTINUATION
 */


public open class Frame <: ToString {
    var myLength: UInt32
    var myType: UInt8
    var myFlags: UInt8
    var myStreamID: UInt32

    public prop let length: UInt32 {
        get() {
            return this.myLength
        }
    }

    public prop let types: UInt8 {
        get() {
            return this.myType
        }
    }

    public prop let flags: UInt8 {
        get() {
            return this.myFlags
        }
    }

    public prop let streamID: UInt32 {
        get() {
            return this.myStreamID
        }
    }

    public init (length: UInt32, types: UInt8, flags: UInt8, streamID: UInt32) {
        this.myType = types
        this.myFlags = flags
        this.myLength = length
        this.myStreamID = streamID
    }

    public open func toString(): String {
        let sb = StringBuilder()
        let typ: String = match (this.myType) {
            case 0x0 => "DATA"
            case 0x1 => "HEADERS"
            case 0x2 => "PRIORITY"
            case 0x3 => "RST_STREAM"
            case 0x4 => "SETTINGS"
            case 0x5 => "PUSH_PROMISE"
            case 0x6 => "PING"
            case 0x7 => "GOAWAY"
            case 0x8 => "WINDOW_UPDATE"
            case 0x9 => "CONTINUATION"
            case 0xa => "ALTSVC"
            case 0xb => "BLOCKED"
            case 0xc => "ORIGIN"
            case _ => "unknown"
        }
        sb.append(typ)
            .append(": length = ")
            .append(this.myLength)
            .append(": flags = ")
            .append(this.myFlags)
            .append(", streamID = ")
            .append(this.myStreamID)
        return sb.toString()
    }
}

// data
public class GrpcDataFrame <: Frame {
    private var myData: Array<UInt8>
    private var myPadLength: Int64 = 0

    public prop let payload: Array<UInt8> {
        get() {
            return this.myData
        }
    }

    public init(length: UInt32, flags: UInt8, streamID: UInt32, data: Array<UInt8>, padLength: Int64) {
        super(length, FREAM_DATA, flags, streamID)
        this.myData = data
        this.myPadLength = padLength
    }

    public func streamEnded(): Bool {
        return (myFlags & FLAG_END_STREAM) == FLAG_END_STREAM
    }
}

public class GrpcHeadersFrame <: Frame {

    /*
     * Is the 31 bit stream identifier of the stream on which this stream depends.
     * Zero means no dependency.
     */
    private var myStreamDependency: Int64 = 0
    private var myWeight: Int64 = 0
    private var myExclusive: Bool = false

    private var headerBlocks: Array<UInt8>

    public prop let payload: Array<UInt8> {
        get() {
            return this.headerBlocks
        }
    }

    public prop let streamDependency: Int64 {
        get() {
            return this.myStreamDependency
        }
    }
    public prop let weight: Int64 {
        get() {
            return this.myWeight
        }
    }
    public prop let exclusive: Bool {
        get() {
            return this.myExclusive
        }
    }

    public init(length: UInt32, flags: UInt8, streamID: UInt32, headerBlocks: Array<UInt8>) {
        super(length, FREAM_HEADERS, flags, streamID)
        this.headerBlocks = headerBlocks
    }

    public func setPriority(streamDependency: Int64, exclusive: Bool, weight: Int64) {
        this.myStreamDependency = streamDependency
        this.myExclusive = exclusive
        this.myWeight = weight
    }

    public func streamEnded(): Bool {
        return (myFlags & FLAG_END_STREAM) == FLAG_END_STREAM
    }

    public func headersEnded(): Bool {
        return (myFlags & FLAG_END_HEADERS) == FLAG_END_HEADERS
    }

    public func hasPriority(): Bool {
        return (myFlags & FLAG_PRIORITY) == FLAG_PRIORITY
    }
}

// Priority
public class GrpcPriorityFrame <: Frame {
    private var myStreamDependency: Int64 = 0
    private var myWeight: Int64 = 0
    private var myExclusive: Bool = false

    public prop let streamDependency: Int64 {
        get() {
            return this.myStreamDependency
        }
    }
    public prop let weight: Int64 {
        get() {
            return this.myWeight
        }
    }
    public prop let exclusive: Bool {
        get() {
            return this.myExclusive
        }
    }

    public init(length: UInt32, streamID: UInt32, streamDependency: Int64, exclusive: Bool, weight: Int64) {
        super(length, FREAM_PRIORITY, 0, streamID)
        this.myStreamDependency = streamDependency
        this.myExclusive = exclusive
        this.myWeight = weight
    }
}

public class GrpcRSTStreamFrame <: Frame {
    private var myErrCode: UInt32

    public prop let errCode: UInt32 {
        get() {
            return this.myErrCode
        }
    }

    public init(length: UInt32, streamID: UInt32, errCode: UInt32) {
        super(length, FREAM_RST_STREAM, 0, streamID)
        this.myErrCode = errCode
    }
}

// setting
public class GrpcSettingsFrame <: Frame {
    private var myParameters: Array<UInt32> = Array<UInt32>([0, 0, 0, 0, 0, 0])
    private var headerBlocks: Array<UInt8>

    public static let MAX_PARAM: Int64 = 0x6

    public prop let payload: Array<UInt8> {
        get() {
            return this.headerBlocks
        }
    }
    public prop let parameters: Array<UInt32> {
        get() {
            return this.myParameters
        }
    }

    public init(length: UInt32, flags: UInt8, buf: Array<UInt8>) {
        super(length, FREAM_SETTINGS, flags, 0)
        this.headerBlocks = buf
        var index: Int64 = 0
        for (i in 0..(length / 6)) {
            let id: Int64 = Int64(UInt32(buf[1 + index]) | UInt32(buf[0 + index])<<8)
            let val: UInt32 = UInt32(buf[5 + index]) | UInt32(buf[4 + index])<<8 | UInt32(buf[3 + index])<<16 | UInt32(buf[2 + index])<<24
            if (id > 0 && id <= MAX_PARAM) {
                this.myParameters[Int64(id - 1)] = val
            }
            index += 6
        }
    }

    public func isAck(): Bool {
        return (myFlags & FLAG_ACK) == FLAG_ACK
    }

    public func toString() {
        let sb = StringBuilder()
        sb.append(super.toString())
          .append(" [Settings: ")

        for (i in 0..6) {
            if (myParameters[i] != 0) {
                sb.append(name(i))
                  .append("=")
                  .append(parameters[i])
                  .append(' ')
            }
        }
        sb.append(']')
        return sb.toString()
    }

    private func name(i: Int64): String {
        return match (i + 1) {
            case 1 => "HEADER_TABLE_SIZE"
            case 2 => "ENABLE_PUSH"
            case 3 => "MAX_CONCURRENT_STREAMS"
            case 4 => "INITIAL_WINDOW_SIZE"
            case 5 => "MAX_FRAME_SIZE"
            case 6 => "MAX_HEADER_LIST_SIZE"
            case _ => "unknown parameter"
        }
    }

    public func setParameter(paramID: Int64, value: UInt32) {
        if (paramID > MAX_PARAM) {
            throw IllegalArgumentException("illegal parameter set")
        }
        this.myParameters[paramID-1] = value
    }

    public func getParameter(paramID: Int64): UInt32 {
        if (paramID > MAX_PARAM) {
            throw IllegalArgumentException("illegal parameter get")
        }
        return this.myParameters[paramID - 1]
    }

}

public class GrpcPushPromiseFrame <: Frame {
    private var myPadLength: Int64 = 0
    private var myPromiseID: Int64 = 0
    private var headerBlocks: Array<UInt8>

    public prop let promiseID: Int64 {
        get() {
            return this.myPromiseID
        }
    }

    public prop let payload: Array<UInt8> {
        get() {
            return this.headerBlocks
        }
    }

    public init(length: UInt32, flags: UInt8, streamID: UInt32, headerBlocks: Array<UInt8>, myPadLength: Int64, myPromiseID: Int64){
        super(length, FREAM_PUSH_PROMISE, flags, streamID)
        this.headerBlocks = headerBlocks
        this.myPadLength = myPadLength
        this.myPromiseID = myPromiseID
    }

    public func headersEnded(): Bool {
        return (myFlags & FLAG_END_HEADERS) == FLAG_END_HEADERS
    }
}

// ping
public class GrpcPingFrame <: Frame {

    private let myData: Array<UInt8>

    public prop let payload: Array<UInt8> {
        get() {
            return this.myData
        }
    }

    public init(flags: UInt8) {
        this(8, flags, [0, 0, 0, 0, 0, 0, 0, 0])
    }
    public init(length: UInt32, flags: UInt8, data: Array<Byte>) {
        super(length, FREAM_PING, flags, 0)
        if (data.size != 8) {
            throw Exception("ping length != 8")
        }
        this.myData = data
    }

    public func isAck(): Bool {
        return (myFlags & FLAG_ACK) == FLAG_ACK
    }
}

public class GrpcGoAwayFrame <: Frame {
    private var myLastStreamID: UInt32 = 0
    private var myErrCode: UInt32
    private var myDebugData: Array<Byte>

    public prop let errCode: UInt32 {
        get() {
            return this.myErrCode
        }
    }
    public prop let lastStreamID: UInt32 {
        get() {
            return myLastStreamID
        }
    }
    public prop let payload: Array<Byte> {
        get() {
            return this.myDebugData
        }
    }

    public init(length: UInt32, lastStreamID: UInt32, errCode: UInt32) {
        this(length, lastStreamID, errCode, Array<Byte>())
    }

    public init(length: UInt32, lastStreamID: UInt32, errCode: UInt32, debugData: Array<Byte>) {
        super(length, FREAM_GOAWAY, 0, 0)
        this.myLastStreamID = lastStreamID
        this.myErrCode = errCode
        this.myDebugData = debugData
    }
}

public class GrpcWindowUpdateFrame <: Frame {
    private let myIncrement: UInt32

    public prop let increment: UInt32 {
        get() {
            return myIncrement
        }
    }

    public init(streamID: UInt32, increment: UInt32) {
        super(4, FREAM_WINDOW_UPDATE, 0, streamID)
        this.myIncrement = increment
    }
}

public class GrpcContinuationFrame <: Frame {
    private var headerBlocks: Array<UInt8>

    public prop let payload: Array<UInt8> {
        get() {
            return this.headerBlocks
        }
    }

    public init(length: UInt32, flags: UInt8, streamID: UInt32, headerBlocks: Array<UInt8>) {
        super(length, FREAM_CONTINUATION, flags, streamID)
        this.headerBlocks = headerBlocks
    }

    public func headersEnded(): Bool {
        return (myFlags & FLAG_END_HEADERS) == FLAG_END_HEADERS
    }
}

public class UnknownFrame <: Frame {
    private var headerBlocks: Array<UInt8>

    public prop let payload: Array<UInt8> {
        get() {
            return this.headerBlocks
        }
    }

    public init(){
        super(0, FREAM_ERRORS, 0, 0)
        this.headerBlocks = EMPTY_ARRAY_UINT8
    }

    public init(length: UInt32, flags: UInt8, streamID: UInt32, headerBlocks: Array<UInt8>) {
        super(length, FREAM_ERRORS, flags, streamID)
        this.headerBlocks = headerBlocks
    }
}

/*
 * It is the representation of a header frame and zero or more consecutive frames, as well as the decoding of its HPACK encoded content.
 * This type of frame will not appear on the line. It will only be returned by Framer when Framer ReadMetaHeaders is set.
 */
public class MetaHeadersFrame <: Frame {
    public var headersFrame: Frame
    public var fields: Array<HeaderField>

    /*
     * Truncation refers to whether the maximum header list size limit is reached and whether the field is incomplete.
     * However, the hpack decoder state is still valid.
     */
    public var truncated: Bool

    public init(headersFrame!: Frame = ERROR_FRAME,
                fields!: Array<HeaderField> = Array<HeaderField>(),
                truncated!: Bool = false){
        super(headersFrame.length, headersFrame.types, headersFrame.flags, headersFrame.streamID)
        this.headersFrame = headersFrame
        this.fields = fields
        this.truncated = truncated
    }

    public func isNull(): Bool {
        return this.fields.size == 0 && !this.truncated && this.types == FREAM_ERRORS && this.flags == 0 && this.streamID == 0
    }

    public func checkPseudos(): GrpcError {
        var isRequest: Bool = false
        var isResponse: Bool = false
        let pf: Array<HeaderField> = pseudoFields()
        var index: Int64 = 0
        let num: Int64 = pf.size
        for (i in 0..num) {
            let hf: HeaderField = pf[i]
            let name: String = hf.name
            if (name.equals(":method") || name.equals(":path") || name.equals(":scheme") || name.equals(":authority")) {
                isRequest = true
            } else if (name.equals(":status")) {
                isResponse = true
            } else {
                return GrpcError(GrpcUnknown, "invalid pseudo-header ${name}")
            }

            for (j in 0..index) {
                let hf2: HeaderField = pf[j]
                if (name.equals(hf2.name)) {
                    return GrpcError(GrpcUnknown, "duplicate pseudo-header ${name}")
                }
            }
            index++
        }
        if (isRequest && isResponse) {
            return GrpcError(GrpcUnknown, "mix of request and response pseudo headers")
        }
        return NULL_ERR
    }

    //Returns the pseudo header field of mh. The caller does not own the returned slice.
    public func pseudoFields(): Array<HeaderField> {
        let num: Int64 = this.fields.size
        for (i in 0..num) {
            if (!isPseudo(this.fields[i])) {
                return this.fields[0..i]
            }
        }
        return this.fields
    }
}

/* FrameHeader is the 9 byte header of all HTTP/2 frames. */
public class FrameHeader {
    public var length: UInt32
    public var types: UInt8
    public var flags: UInt8
    public var streamID: UInt32

    public init (length!: UInt32, types!: UInt8, flags!: UInt8, streamID!: UInt32) {
        this.types = types
        this.flags = flags
        this.length = length
        this.streamID = streamID
    }
}