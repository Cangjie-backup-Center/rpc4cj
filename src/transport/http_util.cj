package transport

from std import sync.*
from std import collection.*
from std import io.*
from std import time.*
from std import math.*
from std import random.*
from std import socket.*
from net import tls.*
from net import http.*
from encoding import base64.*

from http2 import frame.*
from http2 import buffer.*
from http2 import hpack.*
from http2 import http.*
from http2 import proto.*
from protobuf import protobuf.*

import util.*
import exceptions.*
import buffer.*


let ERROR_FRAME: Http2Frame = Http2Frame()

//Standard fill character '=' ->61
let StdPadding: Int32 = 61
let NoPadding: Int32 = -1
let encodeStd: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

let http2MaxFrameLen: Int64 = 16384 // 16KB frame
let http2InitHeaderTableSize: Int64 = 4096

//Designed as enum type, matching socket/io and other types, and executing the corresponding write method
public enum GRPCConn {
    | SocketConn(Socket)
    | TlsConn(TlsSocket)
    | OutputStreamConn(OutputStream)
    | InputStreamConn(InputStream)

    public func read(buffer: Array<Byte>): Int64 {
        return match(this) {
            case SocketConn(conn) => conn.read(buffer)
            case TlsConn(conn) => conn.read(buffer)
            case InputStreamConn(conn) => conn.read(buffer)
            case _ => throw Exception("There is no matching Conn value type that can call the read function.")
        }
    }

    public func read(buffer: Array<Byte>, timeout: Duration): Int64 {
        return match(this) {
            case SocketConn(conn) => conn.read(buffer, timeout)
            case _ => throw Exception("There is no matching Conn value type that can call the read function with a timeout limit.")
        }
    }

    public func write(buffer: Array<Byte>): Unit {
        return match(this) {
            case SocketConn(conn) => conn.write(buffer)
            case TlsConn(conn) => conn.write(buffer)
            case OutputStreamConn(conn) => conn.write(buffer)
            case _ => throw Exception("There is no matching Conn value type that can call the write function.")
        }
    }

    public func write(buffer: Array<Byte>, timeout: Duration): Unit {
        return match(this) {
            case SocketConn(conn) => conn.write(buffer, timeout)
            case _ => throw Exception("There is no matching Conn value type that can call the write function with a timeout limit.")
        }
    }

    public func close(): Unit {
        return match(this) {
            case SocketConn(conn) =>
                conn.close()
            case TlsConn(conn) =>
                conn.close()
            case _ => throw Exception("There is no matching Conn value type that can call the close function.")
        }
    }

    public func getLocalAddr(): SocketAddress {
        return match(this) {
            case SocketConn(conn) => conn.localAddress.getOrThrow()
            case TlsConn(conn) => conn.socket.localAddress.getOrThrow()
            case _ => throw Exception("There is no matching Conn value type that can get localAddress.")
        }
    }

    public func getRemoteAddr(): SocketAddress {
        return match(this) {
            case SocketConn(conn) => conn.remoteAddress
            case TlsConn(conn) => conn.socket.remoteAddress
            case _ => throw Exception("There is no matching Conn value type that can get remoteAddress.")
        }
    }
}

public enum GRPCServer {
    | GrpcSocketS(SocketServer)
    | GrpcTlsS(TlsSocketServer)

    public func accept(): GRPCConn {
        return match(this) {
            case GrpcSocketS(server) => SocketConn(server.accept())
            case GrpcTlsS(server) => TlsConn(server.accept())
        }
    }

    public func accept(timeout: Duration): GRPCConn {
        return match(this) {
            case GrpcSocketS(server) => SocketConn(server.accept(timeout))
            case GrpcTlsS(server) => throw Exception("TlsSocketServer has not accept(timeout: Duration) function.")
        }
    }

    public func toString(): String {
        return match(this) {
            case GrpcSocketS(server) => server.toString()
            case GrpcTlsS(server) => server.toString()
        }
    }

    public func getAddr(): SocketAddress {
        return match(this) {
            case GrpcSocketS(server) => server.address
            case GrpcTlsS(server) => server.address
        }
    }

    public func close(): Unit {
        return match(this) {
            case GrpcSocketS(server) => server.close()
            case GrpcTlsS(server) => server.close()
        }
    }

    public func isClosed(): Bool {
        return match(this) {
            case GrpcSocketS(server) => server.isClosed()
            case GrpcTlsS(server) => server.isClosed()
        }
    }
}

public class BufWriter {
    protected var buf       : Array<UInt8>
    protected var offset    : Int64 = 0
    protected var batchSize : Int64

    protected var conn      : GRPCConnSocket
    protected var err       : GrpcError = NULL_ERR

    public var directReadWrite: Bool = true

    public init(batchSize: Int64, conn: GRPCConnSocket, err!: GrpcError = NULL_ERR, directReadWrite!: Bool = true) {
        this.buf = Array<UInt8>(batchSize * 2, item: 0)
        this.batchSize = batchSize
        this.conn = conn
        this.err = err
        this.directReadWrite = directReadWrite
    }

    public func write(src: Array<UInt8>): (Int64, GrpcError) {
        if (!this.err.isNull()) {
            return (0, this.err)
        }
        if (this.directReadWrite || this.batchSize == 0) {
            try {
                this.conn.write(src)
            } catch (e: SocketException) {
                this.err = GrpcError(GrpcUnknown, e.toString())
            }
            return (src.size, this.err)
        }
        var data: Array<UInt8> = src
        var num: Int64 = 0
        var err: GrpcError = NULL_ERR

        var bufferNum: Int64 = data.size
        while (bufferNum > 0) {
            let sum: Int64 = this.buf.size - this.offset
            var nn: Int64 = sum
            if (sum > bufferNum) {
                nn = bufferNum
            }
            for (i in 0..nn) {
                this.buf[this.offset + i] = data[i]
            }

            if (nn >= bufferNum) {
                data = EMPTY_ARRAY_UINT8
            } else {
                data = data[nn..bufferNum]
            }

            bufferNum -= nn
            this.offset += nn

            num += nn
            if (this.offset >= this.batchSize) {
                err = this.flush()
            }
        }
        return (num, err)
    }
    
    public func flush(): GrpcError {
        if (!this.err.isNull()) {
            return this.err
        }
        if (this.offset == 0) {
            return NULL_ERR
        }
        try {
            this.conn.write(this.buf[0..this.offset])
        } catch (e: Exception) {
            this.err = GrpcError(GrpcUnknown, e.toString())
        }

        this.offset = 0
        return this.err
    }

    public func read(srcRead: Array<UInt8>): (Int64, GrpcError) {
        try {
            let num: Int64 = this.conn.read(srcRead)
            return (num, NULL_ERR)
        } catch (e: SocketException) {
            this.err = GrpcError(GrpcUnknown, e.toString())
        }
        return (-1, this.err)
    }
}

let EMPTY_MHFRAME: MetaHeadersFrame = MetaHeadersFrame()

/*
 * It is the representation of a header frame and zero or more consecutive frames, as well as the decoding of its HPACK encoded content.
 * This type of frame will not appear on the line. It will only be returned by Framer when Framer ReadMetaHeaders is set.
 */
public class MetaHeadersFrame <: Http2Frame {
    public var headersFrame: Http2Frame
    public var fields: ArrayList<HeaderField>

    /*
     * Truncation refers to whether the maximum header list size limit is reached and whether the field is incomplete.
     * However, the hpack decoder state is still valid.
     */
    public var truncated: Bool

    public init(headersFrame!: Http2Frame = ERROR_FRAME,
                fields!: ArrayList<HeaderField> = ArrayList<HeaderField>(),
                truncated!: Bool = false){
        super(mytypes: headersFrame.getType(),
                myflags: headersFrame.getFlags(),
                mystreamID: headersFrame.getStreamID(),
                data: headersFrame.getData())
        this.headersFrame = headersFrame
        this.fields = fields
        this.truncated = truncated
    }

    public func isNull(): Bool {
        return this.fields.size == 0 && !this.truncated && this.headersFrame.getType() == UInt8.Max && this.headersFrame.getFlags() == 0 && this.headersFrame.getStreamID() == 0
    }

    public func checkPseudos(): GrpcError {
        var isRequest: Bool = false
        var isResponse: Bool = false
        let pf: Array<HeaderField> = pseudoFields()
        var index: Int64 = 0
        for (hf in pf) {
            let name: String = hf.name
            if (name.equals(":method") || name.equals(":path") || name.equals(":scheme") || name.equals(":authority")) {
                isRequest = true
            } else if (name.equals(":status")) {
                isResponse = true
            } else {
                return GrpcError(GrpcUnknown, "invalid pseudo-header ${name}")
            }

            let pf2: Array<HeaderField> = pf[0..index]
            for (hf2 in pf2) {
                if (name.equals(hf2.name)) {
                    return GrpcError(GrpcUnknown, "duplicate pseudo-header ${name}")
                }
            }
            index++
        }
        if (isRequest && isResponse) {
            return GrpcError(GrpcUnknown, "mix of request and response pseudo headers")
        }
        return NULL_ERR
    }

    //Returns the pseudo header field of mh. The caller does not own the returned slice.
    public func pseudoFields(): Array<HeaderField> {
        var num: Int64 = 0
        for (hf in this.fields) {
            if (!isPseudo(hf)) {
                return Array<HeaderField>(this.fields[0..num])
            }
            num++
        }
        return Array<HeaderField>(this.fields)
    }
}

/*
 * Reports whether the header field is an http2 pseudo header. That is, it reports whether it starts with a colon.
 * However, there is no guarantee that it is a valid pseudo header field.
 */
public func isPseudo(hf: HeaderField): Bool {
    return hf.name.size != 0 && hf.name[0] == ':'
}

public func timeoutUnitToDuration(char: Char): (Duration, Bool) {
    if (char == 'H') {
        return (Duration.hour(), true)
    } else if (char == 'M') {
        return (Duration.minute(), true)
    } else if (char == 'S') {
        return (Duration.second(), true)
    } else if (char == 'm') {
        return (Duration.millisecond(), true)
    } else if (char == 'u') {
        return (Duration.microsecond(), true)
    } else if (char == 'n') {
        return (Duration.nanosecond(), true)
    }
    return (EMPTY_TIME, false)
}

public func decodeTimeout(s: String): (Duration, GrpcError) {
    let size: Int64 = s.size
    if (size < 2) {
        return (EMPTY_TIME, GrpcError(GrpcUnknown, "transport: timeout string is too short: ${s}."))
    }
    if (size > 9) {
        return (EMPTY_TIME, GrpcError(GrpcUnknown, "transport: timeout string is too long: ${s}."))
    }
    let char: Char = s[size - 1]
    let (d, ok): (Duration, Bool) = timeoutUnitToDuration(char)
    if (!ok) {
        return (EMPTY_TIME, GrpcError(GrpcUnknown, "transport: timeout unit is not recognized: ${s}."))
    }

    let t: Int64 = Int64.parse(s[0..(size-1)])

    let maxHours: Int64 = Int64.Max / Int64(60 * 60 * 1000 * 1000 * 1000)
    if (d == Duration.hour() && t > maxHours) {
        return (Duration.nanosecond(Int64.Max), NULL_ERR)
    }
    return (d * t, NULL_ERR)
}

//Check whether the hdr should be propagated to the user visible metadata, even if it is classified as "reserved", as described above.
public func isWhitelistedHeader(hdr: String): Bool {
    return hdr.equals(":authority") || hdr.equals("user-agent")
}

public func decodeMetadataHeader(k: String, v: String): (String, GrpcError) {
    if (k.endsWith(binHdrSuffix)) {
        let (buf, err): (Array<UInt8>, GrpcError) = decodeBinHeader(v)
        return (String.fromUtf8(buf), err)
    }
    return (v, NULL_ERR)
}

//Returns the bytes represented by the base64 string s.
public func decodeBinHeader(str: String): (Array<UInt8>, GrpcError) {
    let res: Option<Array<UInt8>> = fromBase64String(str)
    match (res) {
        case Some(buf) => return (buf, NULL_ERR)
        case None => return (EMPTY_ARRAY_UINT8, GrpcError(GrpcUnknown, "decoding of Base64 encoded string failed."))
    }
}

