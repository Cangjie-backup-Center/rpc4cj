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