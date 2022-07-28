/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars some util func.
 */
package grpc

from std import collection.*

from std import math.*

/* let member COMPRESSION_NONE type is UInt8 */
let COMPRESSION_NONE: UInt8 = 0 // no compression
/* let member COMPRESSION_MADE type is UInt8 */
let COMPRESSION_MADE: UInt8 = 1 // compressed
/* let member PAYLOAD_LEN type is UInt32 */
let PAYLOAD_LEN: UInt32 = 1
/* let member SIZE_LEN type is UInt32 */
let SIZE_LEN: UInt32    = 4
/* let member HEADER_LEN type is UInt32 */
let HEADER_LEN: UInt32  = PAYLOAD_LEN + SIZE_LEN

/*
 * The class is CallInfo
 * @author chenshushen
 * @since 0.30.4
 */
class CallInfo {
    /* var member compressorType type is String */
    var compressorType: String = ""
    /* var member failFast type is Bool */
    var failFast: Bool = false
    /* var member maxReceiveMessageSize type is Int64 */
    var maxReceiveMessageSize: Int64 = 0
    /* var member maxSendMessageSize type is Int64 */
    var maxSendMessageSize: Int64 = 0
    /* var member contentSubtype type is String */
    var contentSubtype: String = ""
    /* var member maxRetryRPCBufferSize type is Int64 */
    var maxRetryRPCBufferSize: Int64 = 0
    /* var member codec type is BaseCodec */
    var codec: BaseCodec = BaseCodec()
}

/*
 * The interface is CallOption
 * @author chenshushen
 * @since 0.30.4
 */
interface CallOption {
    /*
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    func before(c: CallInfo): Unit
    /*
     * The Function is after
     *
     * @param c of CallInfo
     * @param attempt of ClientStreamAttempt
     *
     * @return Type of Unit
     */
    func after(c: CallInfo, attempt: ClientStreamAttempt): Unit
}

/*
 * The Function is encode
 *
 * @param bc of BaseCodec
 * @param msg of Any
 *
 * @return Type of ArrayList<Byte>
 */
func encode(bc: BaseCodec, msg: Any): ArrayList<Byte> {
    var data = bc.marshal(msg)
    if (data.size() > Int64(math.MaxUInt32)) {
        throw Exception("message too large")
    }
    return data
}

/*
 * The Function is msgHeader
 *
 * @param data of ArrayList<Byte>
 *
 * @return Type of (ArrayList<Byte>, ArrayList<Byte>)
 */
func msgHeader(data: ArrayList<Byte>): (ArrayList<Byte>, ArrayList<Byte>) {
    var hdr = ArrayList<Byte>(Int64(HEADER_LEN))
    hdr.append(COMPRESSION_NONE)
    var s = data.size()
    hdr.append(UInt8(s >> 24))
    hdr.append(UInt8(s >> 16))
    hdr.append(UInt8(s >> 8))
    hdr.append(UInt8(s))
    return (hdr, data)
}

/*
 * The Function is handleTarget
 *
 * @param target of String
 *
 * @return Type of (String, UInt16)
 */
func handleTarget(target: String): (String, UInt16) {
    var ipaddress = target.split('/')[0]
    var address = ipaddress.split(':')
    return (address[0].toString(), parseUInt16(address[1].toString()).getOrThrow())
}

/*
 * The Function is handleData
 *
 * @param hdr of ArrayList<Byte>
 * @param data of ArrayList<Byte>
 *
 * @return Type of StringStream
 */
func handleData(hdr: ArrayList<Byte>, data: ArrayList<Byte>): StringStream {
    var grpcHdr: Array<UInt8> = Array<UInt8>(hdr)
    var grpcData: Array<UInt8> = Array<UInt8>(data)
    var ss: StringStream = StringStream(String.fromUtf8(grpcHdr))
    ss.appends(String.fromUtf8(grpcData))
    return ss
}

/*
 * The Function is maxCallRecvMsgSize
 *
 * @param bytes of Int64
 *
 * @return Type of CallOption
 */
func maxCallRecvMsgSize(bytes: Int64): CallOption {
    return MaxRecvMsgSizeCallOption(bytes)
}

/*
 * The class is MaxRecvMsgSizeCallOption inherited from CallOption
 * @author chenshushen
 * @since 0.30.4
 */
class MaxRecvMsgSizeCallOption <: CallOption{
    /* var member maxRecvMsgSize type is Int64 */
    var maxRecvMsgSize: Int64

    /*
     * The Function is init constructor
     *
     * @param maxRecvMsgSize of Int64
     */
    init (maxRecvMsgSize: Int64) {
        this.maxRecvMsgSize = maxRecvMsgSize
        before(CallInfo())
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.maxReceiveMessageSize = maxRecvMsgSize
    }

    /**
     * The Function is after
     *
     * @param c of CallInfo
     * @param attempt of ClientStreamAttempt
     *
     * @return Type of Unit
     */
    public func after(c: CallInfo, attempt: ClientStreamAttempt): Unit {}
}

/*
 * The Function is callCustomCodec
 *
 * @param codec of BaseCodec
 *
 * @return Type of CallOption
 */
func callCustomCodec(codec: BaseCodec): CallOption {
    return CustomCodecCallOption(codec)
}

/*
 * The class is CustomCodecCallOption inherited from CallOption
 * @author chenshushen
 * @since 0.30.4
 */
class CustomCodecCallOption <: CallOption {
    var codec: BaseCodec

    /*
     * The Function is init constructor
     *
     * @param codec of BaseCodec
     */
    init (codec: BaseCodec) {
        this.codec = codec
        before(CallInfo())
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.codec = this.codec
    }
    /**
     * The Function is after
     *
     * @param c of CallInfo
     * @param attempt of ClientStreamAttempt
     *
     * @return Type of Unit
     */
    public func after(c: CallInfo, attempt: ClientStreamAttempt): Unit {}
}