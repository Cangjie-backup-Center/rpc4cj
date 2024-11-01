/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file The file declars the Http2Frame class.
 */

package rpc4cj.http2.frame

internal import std.math.*

let FRAME_HEADER_SIZE: Int64 = 9
let NO_FLAGS = 0
let ZERO_STREAM = 0


func remaining(datas: Collection<RpcByteBuffer>, _: Int64): Int64 {
    var remain = 0
    for (data in datas) {
        remain += data.remaining()
        if (remain > Int64(Int32.Max)) {
            throw IllegalArgumentException()
        }
    }
    return remain
}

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
 * | DATA
 * | HEADERS
 * | PRIORITY
 * | RST_STREAM
 * | SETTINGS
 * | PUSH_PROMISE
 * | PING
 * | GOAWAY
 * | WINDOW_UPDATE
 * | CONTINUATION
 * | ALTSVC
 * | BLOCKED
 * | ORIGIN
 * | ERRORS
 * | MAGIC
 */
public abstract class Http2Frame <: ToString {
    var myStreamid: Int64
    var myFlags: Int64
    public prop TYPE: Int64
    public prop length: Int64
    public mut prop streamid: Int64 {
        get() {
            return this.myStreamid
        }
        set(value) {
            this.myStreamid = value
        }
    }

    public mut prop flags: Int64 {
        get() {
            return this.myFlags
        }
        set(value) {
            this.myFlags |= value
        }
    }

    public init(streamid: Int64, flags: Int64) {
        this.myStreamid = streamid
        this.myFlags = flags
    }

    public open func getFlag(f: Int64): Bool {
        return (this.myFlags & f) != 0
    }

    public open func toString(): String {
        let sb = StringBuilder()
        let typ: String = match (this.TYPE) {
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
        sb.append(": length=")
        sb.append(this.length)
        sb.append(", streamid=")
        sb.append(this.streamid)

        sb.append(", flags=")
        sb.append(this.flags)
        return sb.toString()
    }
}

// data
public class DataFrame <: Http2Frame {
    private var myPadLength: Int64 = 0
    private var myData: Collection<RpcByteBuffer>
    private var myDataLength: Int64 = -1
    public static let END_STREAM: Int64 = 0x1
    public static let PADDED: Int64 = 0x8
    public prop TYPE: Int64 {
        get() {
            return 0x0
        }
    }

    public prop length: Int64 {
        get() {
            return if ((flags & PADDED) != 0) {
                this.myDataLength + this.myPadLength + 1 
            } else {
                this.myDataLength
            }
        }
    }

    public prop data: Collection<RpcByteBuffer> {
        get() {
            return myData
        }
    }

    public prop padLength: Int64 {
        get() {
            return myPadLength
        }
    }

    public prop padloadLength: Int64 {
        get() {
            return if ((flags & PADDED) != 0) {
                myDataLength + (1 + padLength)
            } else {
                myDataLength
            }
        }
    }

    public init(streamid: Int64, flags: Int64, data: RpcByteBuffer) {
        this(streamid, flags, [data])
    }

    public init(streamid: Int64, flags: Int64, datas: Collection<RpcByteBuffer>) {
        super(streamid, flags)
        this.myData = datas
        this.myDataLength = remaining(datas, Int64(Int32.Max))
    }

    public init(streamid: Int64, flags: Int64, datas: Collection<RpcByteBuffer>, padLength: Int64) {
        this(streamid, flags, datas)
        if (padLength > 0) {
            this.myPadLength = padLength
            this.flags = PADDED
        }
    }
}

// header
public abstract class HeaderFrame <: Http2Frame {
    let myHeaderBlocks: Collection<RpcByteBuffer>
    let myHeaderLength: Int64

    public static let END_STREAM: Int64 = 0x1
    public static let END_HEADERS: Int64 = 0x4

    public prop headerBlocks: Collection<RpcByteBuffer>{
        get() {
            return myHeaderBlocks
        }
    }

    public prop headerLength: Int64 {
        get() {
            return myHeaderLength
        }
    }

    public init(streamid: Int64, flags: Int64, headersBlocks: Collection<RpcByteBuffer>) {
        super(streamid, flags)
        this.myHeaderBlocks = headersBlocks
        this.myHeaderLength = remaining(headersBlocks, Int64(Int32.Max))
    }

    public open func endHeaders(): Bool {
        return super.getFlag(END_HEADERS)
    }
}

public class HeadersFrame <: HeaderFrame {
    public static let PADDED : Int64 = 0x8
    public static let PRIORITY = 0x20
    private var myPadLength: Int64 = 0
    private var mystreamDependency: Int64 = 0
    private var myweight: Int64 = 0
    private var myexclusive: Bool = false

    public prop TYPE: Int64 {
        get() {
            return 0x1
        }
    }

    public prop length: Int64 {
        get() {
            return match(((flags & PADDED) != 0, (flags & PRIORITY) != 0)) {
                case (true, true) => myHeaderLength + myPadLength + 1 + 5
                case (true, false) => myHeaderLength + myPadLength + 1
                case (false, true) => myHeaderLength + 5
                case _ => myHeaderLength
            }
        }
    }

    public mut prop padLength: Int64 {
        set(v) {
            this.myPadLength = v
            this.flags = PADDED
        }
        get() {
            return myPadLength
        }
    }

    public prop streamDependency: Int64 {
        get() {
            return mystreamDependency
        }
    }
    public prop weight: Int64 {
        get() {
            return myweight
        }
    }
    public prop exclusive: Bool {
        get() {
            return myexclusive
        }
    }
    
    public init (streamid: Int64, flags: Int64, headerBlocks: Collection<RpcByteBuffer>, padLength: Int64) {
        super(streamid, flags, headerBlocks)
        if (padLength > 0) {
            this.myPadLength = padLength
            this.myFlags |= PADDED
        }
    }

     public init (streamid: Int64, flags: Int64, headerBlocks: Collection<RpcByteBuffer>) {
         super(streamid, flags, headerBlocks)
     }

     public init (streamid: Int64, flags: Int64, headerBlock: RpcByteBuffer) {
         super(streamid, flags, [headerBlock])
     }

    public func setPriority(streamDependency: Int64 , exclusive: Bool , weight: Int64) {
        this.mystreamDependency = streamDependency
        this.myexclusive = exclusive
        this.myweight = weight
        this.flags = PRIORITY
    }
}

// Priority
public class PriorityFrame <: Http2Frame {
    private var mystreamDependency: Int64 = 0
    private var myexclusive: Bool = false
    private var myweight: Int64 = 0

    public prop TYPE: Int64 {
        get() {
            return 0x2
        }
    }

    public prop length: Int64 {
        get() {
            return 5
        }
    }

    public prop streamDependency: Int64 {
        get() {
            return mystreamDependency
        }
    }
    public prop weight: Int64 {
        get() {
            return myweight
        }
    }
    public prop exclusive: Bool {
        get() {
            return myexclusive
        }
    }

    public init (streamid: Int64, streamDependency: Int64, exclusive: Bool, weight: Int64) {
        super(streamid, 0)
        this.mystreamDependency = streamDependency
        this.myexclusive = exclusive
        this.myweight = weight
    }
}

// Reset
public class ResetFrame <: ErrorFrame {
    public prop TYPE: Int64 {
        get() {
            return 0x3
        }
    }

    public prop length: Int64 {
        get() {
            return 4
        }
    }

    public init(streamid: Int64, errorCode: Int64) {
        super(streamid, 0, errorCode)
    }
}

// setting
public class SettingsFrame <: Http2Frame {
    private let parameters: Array<Option<Int64>>
    public static let ACK = 0x1
    public static let MAX_PARAM: Int32 = 0x6

    public prop TYPE: Int64 {
        get() {
            return 0x4
        }
    }

    public prop length: Int64 {
        get() {
            var len = 0
            for (i in parameters where i != None) {
                len += 6
            }
            return len
        }
    }

    public init(flags: Int64) {
        super(0, flags)
        parameters = [None, None, None, None, None, None]
    }

    public func toString() {
        let sb = StringBuilder()
        sb.append(super.toString())
        sb.append(" [Settings: ")

        for (i in 0..6) {
            if (parameters[i] != -1) {
                sb.append(name(i))
                sb.append("=")
                sb.append(parameters[i])
                sb.append(' ')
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
            case _ => "MAX_HEADER_LIST_SIZE"
        }
    }

    public operator func [](paramID: Int64, value!: Int64): Unit{
        if (paramID > parameters.size) {
            throw IllegalArgumentException("illegal parameter")
        }
        parameters[paramID-1] = value
    }

    public operator func [](paramID: Int64): ?Int64 {
        if (paramID > parameters.size) {
            throw IllegalArgumentException("illegal parameter")
        }
        return parameters[paramID - 1]
    }

    func toByteBuffer(buf: RpcByteBuffer) {
        for (i in 0..6) {
            match (parameters[i]) {
                case Some(v) => 
                    buf.putShort(Int16(i + 1)) 
                    buf.putUInt32(UInt32(v))
                case None => continue
            }
        }
    }
}

public class PushPromiseFrame <: HeaderFrame {
    private var mypromisedStream: Int64 = 0 
    private var mypadLength: Int64 = 0
    
    public mut prop padLength: Int64 {
        set(v) {
            this.mypadLength = v
            this.flags = PADDED
        }
        get() {
            return this.mypadLength
        }
    }

    public prop promisedStream: Int64 {
        get() {
            return this.mypromisedStream
        }
    }

    public prop TYPE: Int64 {
        get() {
            return 0x5
        }
    }
    public prop PADDED: Int64 {
        get() {
            return 0x8
        }
    }
    public prop length: Int64 {
        get() {
            return if ((flags & PADDED) != 0) {
                headerLength + 5
            } else {
                headerLength + 4
            }
        }
    }

    public init(streamid: Int64, flags: Int64, promisedStream: Int64, buffers: Collection<RpcByteBuffer>, padLength: Int64){
        super(streamid, flags, buffers)
        this.mypromisedStream = promisedStream
        if (padLength > 0) {
            this.padLength = padLength
        }
    }
}

// ping
public class PingFrame <: Http2Frame {

    private let mydata: Array<Byte>

    public prop data: Array<Byte> {
        get() {
            return this.mydata.clone()
        }
    }

    public prop TYPE: Int64 {
        get() {
            return 0x6
        }
    }

    public prop length: Int64 {
        get() {
            return 8
        }
    }

    public init(flags: Int64) {
        this(flags, [0, 0, 0, 0, 0, 0, 0, 0])
    }
    public init(flags: Int64, data: Array<Byte>) {
        super(0, flags)
        if (data.size != 8) {
            throw FramesEncoderException()
        }
        this.mydata = data.clone()
    }
}

public class GoAwayFrame <: ErrorFrame {
    private var mylastStream: Int64 = 0
    private var mydebugData: Array<Byte>

    public prop TYPE: Int64 {
        get() {
            return 0x7
        }
    }

    public prop length: Int64 {
        get() {
            return 8 + debugData.size
        }
    }

    public prop lastStream: Int64 {
        get() {
            return mylastStream
        }
    }

    public prop debugData: Array<Byte> {
        get() {
            return mydebugData.clone()
        }
    }

    public init(lastStream: Int64, errorCode: Int64) {
        this(lastStream, errorCode, Array<Byte>())
    }

    public init (lastStream: Int64, errorCode: Int64, debugData: Array<Byte>) {
        super(0, 0, errorCode)
        this.mylastStream = lastStream
        this.mydebugData = debugData
    }
}

public class WindowUpdateFrame <: Http2Frame {
    private let mywindowUpdate: Int64
    public prop TYPE: Int64 {
        get() {
            return 0x8
        }
    }

    public prop length: Int64 {
        get() {
            return 4
        }
    }

    public prop update: Int64 {
        get() {
            return mywindowUpdate
        }
    }

    public init(streamid: Int64, windowUpdate: Int64) {
        super(streamid, 0)
        this.mywindowUpdate = windowUpdate
    }
}

public class ContinuationFrame <: HeaderFrame {
    public prop TYPE: Int64 {
        get() {
            return 0x9
        }
    }

    public prop length: Int64 {
        get() {
            return this.headerLength
        }
    }

    public init(streamid: Int64, flags: Int64, headerBlocks: Collection<RpcByteBuffer>) {
        super(streamid, flags, headerBlocks)
    }

    public init(streamid: Int64, headerBlocks: Collection<RpcByteBuffer>) {
        super(streamid, 0, headerBlocks)
    }
}

public class MalformedFrame <: Http2Frame {
    private var myerrorStream: Int64
    private var myerrorCode: Int64
    private var msg: String

    public prop TYPE: Int64 {
        get() {
            return -1
        }
    }

    public prop length: Int64 {
        get() {
            return -1
        }
    }

    public prop errorCode: Int64 {
        get() {
            return myerrorCode
        }
    }

    public prop message: String {
        get() {
            return msg
        }
    }

    public init(errorCode: Int64, msg: String) {
        this(errorCode, 0, msg)
    }

    public init(errorCode: Int64, errorStream: Int64, msg: String) {
        super(0, 0)
        this.myerrorCode = errorCode
        this.myerrorStream = errorStream
        this.msg = msg
    }

    public override func toString() {
        return super.toString() + " [MalformedFrame]"
    }
}

public abstract class ErrorFrame <: Http2Frame {
    public static let LET_NO_ERROR              = 0x0
    public static let LET_PROTOCOL_ERROR        = 0x1
    public static let LET_INTERNAL_ERROR        = 0x2
    public static let LET_FLOW_CONTROL_ERROR    = 0x3
    public static let LET_SETTINGS_TIMEOUT      = 0x4
    public static let LET_STREAM_CLOSED         = 0x5
    public static let LET_FRAME_SIZE_ERROR      = 0x6
    public static let LET_REFUSED_STREAM        = 0x7
    public static let LET_CANCEL                = 0x8
    public static let LET_COMPRESSION_ERROR     = 0x9
    public static let LET_CONNECT_ERROR         = 0xa
    public static let LET_ENHANCE_YOUR_CALM     = 0xb
    public static let LET_INADEQUATE_SECURITY   = 0xc
    public static let LET_HTTP_1_1_REQUIRED     = 0xd
    static let LAST_ERROR                   = 0xd
    static let errorStrings = [
        "Not an error",
        "Protocol error",
        "Internal error",
        "Flow control error",
        "Settings timeout",
        "Stream is closed",
        "Frame size error",
        "Stream not processed",
        "Stream cancelled",
        "Compression state not updated",
        "TCP Connection error on CONNECT",
        "Processing capacity exceeded",
        "Negotiated TLS parameters not acceptable",
        "Use HTTP/1.1 for request"
    ]

    private var myErrorCode: Int64 = -1

    public prop errorCode: Int64 {
        get() {
            return myErrorCode
        }
    }

    public init(streamid: Int64, flags: Int64, error: Int64) {
        super(streamid, flags)
        if (error < LET_NO_ERROR || error > LAST_ERROR) {
            throw IllegalArgumentException("errorCode: ${error} is Illegal Argument.")
        }
        this.myErrorCode = error
    }

    public func toString() {
        return super.toString() + " [Error: ${errorStrings[myErrorCode]}]"
    }
}

