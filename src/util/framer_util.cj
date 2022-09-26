package util

public func getUInt32(data: Array<UInt8>): UInt32 {
    var buf: Array<Byte> = data
    if (buf.size < 4) {
        buf = Array<Byte>(4, item: 0)
        for(i in 0..data.size) {
            buf[i] = data[i]
        }
    }
    return UInt32(buf[3]) | UInt32(buf[2])<<8 | UInt32(buf[1])<<16 | UInt32(buf[0])<<24
}

public func putUInt32(buf: ArrayList<Byte>, num: UInt32): Unit {
    buf.append(UInt8((num >> 24) & 0xFF))
    buf.append(UInt8((num >> 16) & 0xFF))
    buf.append(UInt8((num >> 8) & 0xFF))
    buf.append(UInt8(num & 0xFF))
}


public func putUInt16(buf: Array<Byte>, num: UInt16, index: Int64): Unit {
    if (buf.size < (index + 2)) {
        throw Exception("putUInt16: buf.size too little!")
    }
    buf[index] = UInt8((num >> 8) & 0xFF)
    buf[index + 1] = UInt8(num & 0xFF)
    return
}

public func putByte3(buf: Array<Byte>, num: UInt32, index: Int64): Unit {
    if (buf.size < (index + 3)) {
        throw Exception("putByte3: buf.size too little!")
    }
    buf[index] = UInt8((num >> 16) & 0xFF)
    buf[index + 1] = UInt8((num >> 8) & 0xFF)
    buf[index + 2] = UInt8(num & 0xFF)
    return
}

public func putUInt32(buf: Array<Byte>, num: UInt32, index: Int64): Unit {
    if (buf.size < (index + 4)) {
        throw Exception("putUInt32: buf.size too little!")
    }
    buf[index] = UInt8((num >> 24) & 0xFF)
    buf[index + 1] = UInt8((num >> 16) & 0xFF)
    buf[index + 2] = UInt8((num >> 8) & 0xFF)
    buf[index + 3] = UInt8(num & 0xFF)
    return
}

public func putByteArray(buf: Array<Byte>, src: Array<Byte>, index: Int64): Unit {
    if (buf.size < (src.size + index)) {
        throw Exception("putByteArray: buf.size too little!")
    }
    for(i in 0..src.size) {
        buf[index + i] = src[i]
    }
    return
}

/*
 * Check whether hdr belongs to HTTP2 header reserved by gRPC protocol.
 * Any other headers are classified as user specified metadata.
 */
public func isReservedHeader(hdr: String): Bool {
    if (!hdr.isEmpty() && hdr[0] == ':') {
        return true
    }
    if (hdr.equals("content-type") ||
            hdr.equals("user-agent") ||
            hdr.equals("grpc-message-type") ||
            hdr.equals("grpc-encoding") ||
            hdr.equals("grpc-message") ||
            hdr.equals("grpc-status") ||
            hdr.equals("grpc-timeout") ||
            hdr.equals("grpc-status-details-bin") ||
            /*
             * The previous rpc attempts of grpc and retries of grpc to push back the ms are deliberately excluded.
             * They are "reserved", but their APIs work through metadata on purpose.
             */
            hdr.equals("te")) {
        return true
    } else {
        return false
    }
}

