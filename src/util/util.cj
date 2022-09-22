
package util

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
    var ss: ByteArrayStream = ByteArrayStream()
    ss.write(grpcHdr)
    ss.write(grpcData)
    return ss
}
