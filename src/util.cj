package grpc

from std import math.*

let COMPRESSION_NONE: UInt8 = 0 // no compression
let COMPRESSION_MADE: UInt8 = 1 // compressed
let PAYLOAD_LEN: UInt32 = 1
let SIZE_LEN: UInt32    = 4
let HEADER_LEN: UInt32  = PAYLOAD_LEN + SIZE_LEN

func prepareMsg(m: Any, codec: BaseCodec): (Array<Byte>, Array<Byte>, Array<Byte>) {
    var data: Array<Byte> = encode(codec, m)
    var (hdr, payload) = msgHeader(data)
    return (hdr, payload, data)
}

func encode(bc: BaseCodec, msg: Any): Array<Byte> {
    var data = bc.marshal(msg)
    if (data.size() > Int64(math.MaxUInt32)) {
        throw Exception("message too large")
    }
    return data
}

func msgHeader(data: Array<Byte>): (Array<Byte>, Array<Byte>) {
    var hdr = Array<Byte>(Int64(HEADER_LEN), item: 0)
    hdr[0] = COMPRESSION_NONE
    // Write length of payload into buf
    var s = data.size()
    var index = Int64(PAYLOAD_LEN) + 1
    hdr[index] = UInt8(s >> 24)
    hdr[index + 1] = UInt8(s >> 16)
    hdr[index + 2] = UInt8(s >> 8)
    hdr[index + 3] = UInt8(s)
    return (hdr, data)
}