
package util

from compress import zlib.*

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
 * @param hdr of ArrayList<Byte>
 * @param data of ArrayList<Byte>
 *
 * @return Type of StringStream
 */
public func handleData(hdr: ArrayList<Byte>, data: ArrayList<Byte>): ByteArrayStream {
    var grpcHdr: Array<UInt8> = Array<UInt8>(hdr)
    var grpcData: Array<UInt8> = Array<UInt8>(data)
    if(grpcHdr[0] == 1) {
        var compdata = compress(data)
        var newData: Array<UInt8> = Array<UInt8>(compdata)
        var header = Array<UInt8>(newmsgHeader(compdata))
        var ss: ByteArrayStream = ByteArrayStream()
        ss.write(header)
        ss.write(newData)
        return ss
    }
    var ss: ByteArrayStream = ByteArrayStream()
    ss.write(grpcHdr)
    ss.write(grpcData)
    return ss
}

func compress(inbuf: ArrayList<Byte>): (ArrayList<Byte>) {
    if(inbuf.size < 2) {
        return inbuf
    }
    var dest: ArrayList<Byte> = ArrayList<Byte>()
    try {
        var buf: ByteArrayStream = ByteArrayStream(1024)
        var com: CompressOutputStream = CompressOutputStream(buf, wrap: GzipFormat, bufLen: 1024)
        com.write(Array<Byte>(inbuf))
        com.flush()
        com.close()
        let data: Array<Byte> = buf.readToEnd()
        buf.clear()
        dest.appendAll(data)
    } catch (e: Exception) {
        throw Exception("compress failed")
    }
    return dest
}

func newmsgHeader(data: ArrayList<Byte>): (ArrayList<Byte>) {
    var hdr = ArrayList<Byte>(Int64(HEADER_LEN))
    hdr.append(1)
    var s = data.size
    hdr.append(UInt8((s >> 24) & 0xff))
    hdr.append(UInt8((s >> 16) & 0xff))
    hdr.append(UInt8((s >> 8) & 0xff))
    hdr.append(UInt8(s & 0xff))
    return hdr
}
