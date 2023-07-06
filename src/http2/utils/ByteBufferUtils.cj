


package http2.utils

import http2.buffer.*

public func ByteBufferToArray(buf: ByteBuffer): Array<Byte> {
    return buf.array()[buf.arrayOffset()..buf.limit()+buf.arrayOffset()]
}
