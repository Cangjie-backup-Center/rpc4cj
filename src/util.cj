/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import collection.*

from std import math.*

let COMPRESSION_NONE: UInt8 = 0 // no compression
let COMPRESSION_MADE: UInt8 = 1 // compressed
let PAYLOAD_LEN: UInt32 = 1
let SIZE_LEN: UInt32    = 4
let HEADER_LEN: UInt32  = PAYLOAD_LEN + SIZE_LEN

class CallInfo {
    var compressorType: String = ""
    var failFast: Bool = false
    var maxReceiveMessageSize: Int64 = 0
    var maxSendMessageSize: Int64 = 0
    var contentSubtype: String = ""
    var maxRetryRPCBufferSize: Int64 = 0
    var codec: BaseCodec = BaseCodec()
}

interface CallOption {
    func before(c: CallInfo): Unit
    func after(c: CallInfo, attempt: ClientStreamAttempt): Unit
}

func prepareMsg(m: Any, codec: BaseCodec): (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>) {
    var data: ArrayList<Byte> = encode(codec, m)
    var (hdr, payload) = msgHeader(data)
    return (hdr, payload, data)
}

func encode(bc: BaseCodec, msg: Any): ArrayList<Byte> {
    var data = bc.marshal(msg)
    if (data.size() > Int64(math.MaxUInt32)) {
        throw Exception("message too large")
    }
    return data
}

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

func handleTarget(target: String): (String, UInt16) {
    var ipaddress = target.split('/')[0]
    var address = ipaddress.split(':')
    return (address[0].toString(), parseUInt16(address[1].toString()).getOrThrow())
}

func handleData(hdr: ArrayList<Byte>, data: ArrayList<Byte>): StringStream {
    var grpcHdr: Array<UInt8> = Array<UInt8>(hdr)
    var grpcData: Array<UInt8> = Array<UInt8>(data)
    var ss: StringStream = StringStream(String.fromUtf8(grpcHdr))
    ss.appends(String.fromUtf8(grpcData))
    return ss
}

func maxCallRecvMsgSize(bytes: Int64): CallOption {
    return MaxRecvMsgSizeCallOption(bytes)
}

class MaxRecvMsgSizeCallOption <: CallOption{
    var maxRecvMsgSize: Int64

    init (maxRecvMsgSize: Int64) {
        this.maxRecvMsgSize = maxRecvMsgSize
    }

    public func before(c: CallInfo): Unit {
        c.maxReceiveMessageSize = maxRecvMsgSize
    }

    public func after(c: CallInfo, attempt: ClientStreamAttempt): Unit {}
}

func callCustomCodec(codec: BaseCodec): CallOption {
    return CustomCodecCallOption(codec)
}

class CustomCodecCallOption <: CallOption {
    var codec: BaseCodec

    init (codec: BaseCodec) {
        this.codec = codec
    }

    public func before(c: CallInfo): Unit {
        c.codec = this.codec
    }
    public func after(c: CallInfo, attempt: ClientStreamAttempt): Unit {}
}