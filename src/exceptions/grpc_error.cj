package exceptions

from std import collection.*
from protobuf import protobuf.*

//Indicates that the setting header is illegal due to the state of the stream.
public let ErrIllegalHeaderWrite: GrpcError = GrpcError(insideInternal, "transport: SendHeader called multiple times")

//Indicates that the header list size is greater than the limit set by the peer.
public let ErrHeaderListSizeLimitViolation: GrpcError = GrpcError(insideInternal, "transport: trying to send header list size larger than the limit set by peer")

public let NULL_ERR: GrpcError = GrpcError()
public let EOF_ERR: EOFError = EOFError()

//ErrConnConClosing indicates that the transmission is closing.
public let ErrConnClosing: ConnectionError = ConnectionError("transport is closing", true, NULL_ERR)
public let errPadLength: GrpcError = GrpcError(GrpcUnknown, "pad length too large")
public let errPadBytes: GrpcError = GrpcError(GrpcUnknown, "padding bytes must all be zeros unless allowIllegalWrites is enabled")
public var ErrConnDispatched: GrpcError = GrpcError(GrpcUnknown, "credentials: rawConn is dispatched out of gRPC")
public var statusOK: GrpcError = GrpcError(OK, "")

public var ErrFrameTooLarge: GrpcError = GrpcError(GrpcUnknown, "http2: Frame too large")

public let ErrServerStopped: GrpcError = GrpcError(GrpcUnknown, "grpc: the server has been stopped")

public let ErrShortWrite: GrpcError = GrpcError(GrpcUnknown, "short write")
public let errStreamID: GrpcError = GrpcError(GrpcUnknown, "invalid stream ID")

public let ErrCodeNo: UInt32 = 0x0
public let ErrCodeProtocol: UInt32 = 0x1
public let ErrCodeInternal: UInt32 = 0x2
public let ErrCodeFlowControl: UInt32 = 0x3
public let ErrCodeSettingsTimeout: UInt32 = 0x4
public let ErrCodeStreamClosed: UInt32 = 0x5
public let ErrCodeFrameSize: UInt32 = 0x6
public let ErrCodeRefusedStream: UInt32 = 0x7
public let ErrCodeCancel: UInt32 = 0x8
public let ErrCodeCompression: UInt32 = 0x9
public let ErrCodeConnect: UInt32 = 0xa
public let ErrCodeEnhanceYourCalm: UInt32 = 0xb
public let ErrCodeInadequateSecurity: UInt32 = 0xc
public let ErrCodeHTTP11Required: UInt32 = 0xd

public open class GrpcError {

    public var code: UInt32 = 0
    public var msg: String = ""

    public init() {}

    public init(code: UInt32, msg: String) {
        this.code = code
        this.msg = msg
    }

    public func isNull(): Bool {
        return this.code == 0 && msg.isEmpty()
    }

    public func message(): String {
        return this.msg
    }

    public open func getError(): String {
        return "err code is [${this.code}], " + this.msg
    }

    public func getCode(): UInt32 {
        return this.code
    }

}

public class EOFError <: GrpcError {
    public init() {
        super(0, "EOF")
    }
}

//Indicates that an EOF was encountered while reading a fixed size block or data structure.
public class ErrUnexpectedEOF <: GrpcError {
    public init() {
        super(0, "unexpected EOF")
    }
}

public class NewStreamError <: GrpcError {
    public var err: GrpcError = NULL_ERR
    public var allowTransparentRetry: Bool = false

    public init(err!: GrpcError = NULL_ERR, allowTransparentRetry!: Bool = false) {
        super(GrpcUnknown, "NewStreamError: err.getError()")
        this.err = err
        this.allowTransparentRetry = allowTransparentRetry
    }
}

//StreamError is an error that affects only one stream in an HTTP/2 connection.
public class StreamError <: GrpcError {
    public var streamID: UInt32 = 0
    public var cause: GrpcError = NULL_ERR

    public init(streamID!: UInt32 = 0, code!: UInt32 = 0, cause!: GrpcError = NULL_ERR) {
        super(code, "StreamError: streamID = ${streamID}")
        this.streamID = streamID
        this.cause = cause
    }

    public override func getError(): String {
        if (!this.cause.isNull()) {
            return "stream error: stream ID = ${this.streamID}; error code = ${this.code}; err = ${this.cause.getError()}"
        }
        return "stream error: stream ID = ${this.streamID}; errcode = ${this.code}"
    }
}

//ConnectionError is an error that causes the entire connection to terminate and all active flows to retry.
public class ConnectionError <: GrpcError {

    public var desc: String = ""
    public var temp: Bool = false
    public var err: GrpcError = NULL_ERR

    public init() {
        super(GrpcUnknown, "ConnectionError")
    }
    public init(code: UInt32) {
        super(code, "ConnectionError")
    }
    public init(desc: String, temp: Bool, err: GrpcError) {
        super(GrpcUnknown, "ConnectionError " + desc)
        this.desc = "ConnectionError " + desc
        this.temp = temp
        this.err = err
    }

    public func error(): String {
        return "connection error: desc = " + this.desc
    }

    //Indicates whether this connection error is temporary or fatal.
    public func temporary(): Bool {
        return this.temp
    }

    //Returns the original error for this connection error.
    public func origin(): GrpcError {
        //Never return zero error here. If the original error is zero, it returns itself.
        if (this.err.isNull()) {
            return GrpcError(GrpcUnknown, desc)
        }
        return this.err
    }

    //Returns the original error of this connection error. If the origin is zero, it returns zero.
    public func unwrap(): GrpcError {
        return this.err
    }
}

public class GrpcErrorMessage <: Message & TypedMessage<GrpcErrorMessage> {

    public var code: UInt32 = 0
    public var msg: String = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public init() {}
    public init(code: UInt32, msg: String) {
        this.code = code
        this.msg = msg
    }

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (code != 0) { i_tmp += 1 + varintSize(code) }
        if (!msg.isEmpty()) { i_tmp += 1 + binSize(msg) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        code == 0 && msg.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        code = 0
        msg = ""
        unknownFields.clear()
    }

    public func clone(): GrpcErrorMessage {
        let i_tmp = GrpcErrorMessage()
        i_tmp.code = code
        i_tmp.msg = msg
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => code = src.parseUInt32()
                case 2 => msg = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (code != 0) { out.append(8); out.packVarint(code) }
        if (!msg.isEmpty()) { out.append(18); out.packBin(msg) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (code != 0) { i_tmp.append("code", code) }
        if (!msg.isEmpty()) { i_tmp.append("msg", msg) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { GrpcErrorMessage() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = GrpcErrorMessage(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = GrpcErrorMessage(); i_tmp.unpacki(src); i_tmp }
}
