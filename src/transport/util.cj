/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

package rpc4cj.transport

/* let member COMPRESSION_NONE type is UInt8 */
let COMPRESSION_NONE: UInt8 = 0 // no compression
/* let member COMPRESSION_MADE type is UInt8 */
let COMPRESSION_MADE: UInt8 = 1 // compressed

let EMPTY_ARRAY: Array<Byte> = Array<Byte>()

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
