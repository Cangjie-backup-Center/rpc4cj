
package util

from compress import zlib.*

/* let member COMPRESSION_NONE type is UInt8 */
let COMPRESSION_NONE: UInt8 = 0 // no compression
/* let member COMPRESSION_MADE type is UInt8 */
let COMPRESSION_MADE: UInt8 = 1 // compressed

let EMPTY_ARRAY: Array<Byte> = Array<Byte>()

/*
 * The Function is handleTarget
 *
 * @param target of String
 *
 * @return Type of (String, UInt16)
 */
public func handleTarget(target: String): (String, UInt16) {
    var ipaddress = target.split('/')[0]
    var address = ipaddress.split(':')
    return (address[0].toString(), UInt16.parse(address[1].toString()))
}

/*
 * The Function is handleData
 *
 * @param hdr of Array<Byte>
 * @param data of Array<Byte>
 *
 * @return Type of StringStream
 */
public func handleData(hdr: Array<Byte>, data: Array<Byte>): ByteArrayStream {
    if(hdr[0] == 1) {
        let compdata: Array<Byte> = compress(data)
        let header: Array<Byte> = newmsgHeader(compdata)
        var ss: ByteArrayStream = ByteArrayStream()
        ss.write(header)
        ss.write(compdata)
        return ss
    }
    var ss: ByteArrayStream = ByteArrayStream()
    ss.write(hdr)
    ss.write(data)
    return ss
}

func compress(inbuf: Array<Byte>): Array<Byte> {
    if(inbuf.size < 2) {
        return inbuf
    }
    var dest: Array<Byte> = EMPTY_ARRAY
    try {
        var buf: ByteArrayStream = ByteArrayStream(1024)
        var com: CompressOutputStream = CompressOutputStream(buf, wrap: GzipFormat, bufLen: 1024)
        com.write(Array<Byte>(inbuf))
        com.flush()
        com.close()
        dest = buf.readToEnd()
        buf.clear()
    } catch (e: Exception) {
        throw Exception("compress failed")
    }
    return dest
}

func newmsgHeader(data: Array<Byte>): Array<Byte> {
    let hdr: Array<Byte> = Array<Byte>(Int64(HEADER_LEN), item: 0)
    hdr[0] = COMPRESSION_MADE
    let s: Int64 = data.size
    hdr[1] = UInt8((s >> 24) & 0xff)
    hdr[2] = UInt8((s >> 16) & 0xff)
    hdr[3] = UInt8((s >> 8) & 0xff)
    hdr[4] = UInt8(s & 0xff)
    return hdr
}
