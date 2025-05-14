/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.transport

internal import std.sync.*
internal import std.collection.*
internal import std.io.*
internal import std.time.*
internal import std.math.*
internal import std.random.*
internal import std.net.*
internal import stdx.net.tls.*
internal import stdx.net.http.*
internal import stdx.encoding.base64.*

internal import rpc4cj.http2.hpack.HeaderField
internal import rpc4cj.http2.hpack.Decoder
internal import rpc4cj.http2.hpack.Encoder
internal import rpc4cj.http2.http.H2Response
internal import rpc4cj.http2.http.H1Response
internal import rpc4cj.http2.http.H2Request
internal import rpc4cj.http2.http.SyncByteArrayStream
internal import rpc4cj.http2.buffer.ByteBufferToArray
internal import rpc4cj.http2.frame.DataFrame
internal import rpc4cj.http2.proto.H2ClientConn

internal import protobuf.*

internal import rpc4cj.util.*
internal import rpc4cj.exceptions.*
internal import rpc4cj.buffer.*


//Standard fill character '=' ->61
let StdPadding: Int32 = 61
let NoPadding: Int32 = -1
let encodeStd: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

let http2MaxFrameLen: Int64 = 16384 // 16KB frame
let http2InitHeaderTableSize: Int64 = 4096

//Designed as enum type, matching socket/io and other types, and executing the corresponding write method
public enum GRPCConn {
    | SocketConn(StreamingSocket)
    | TlsConn(TlsSocket)
    | OutputStreamConn(OutputStream)
    | InputStreamConn(InputStream)

    public func read(buf: Array<Byte>): Int64 {
        return match(this) {
            case SocketConn(conn) => conn.read(buf)
            case TlsConn(conn) => conn.read(buf)
            case InputStreamConn(conn) => conn.read(buf)
            case _ => throw Exception("There is no matching Conn value type that can call the read function.")
        }
    }

    public func read(buf: Array<Byte>, timeout: Duration): Int64 {
        return match(this) {
            case SocketConn(conn) => 
                conn.readTimeout = timeout
                conn.read(buf)
            case TlsConn(conn) => conn.read(buf)
            case _ => throw Exception("There is no matching Conn value type that can call the read function with a timeout limit.")
        }
    }

    public func write(buf: Array<Byte>): Unit {
        return match(this) {
            case SocketConn(conn) => conn.write(buf)
            case TlsConn(conn) => conn.write(buf)
            case OutputStreamConn(conn) => conn.write(buf)
            case _ => throw Exception("There is no matching Conn value type that can call the write function.")
        }
    }

    public func write(buf: Array<Byte>, timeout: Duration): Unit {
        return match(this) {
            case SocketConn(conn) => 
                conn.writeTimeout = timeout
                conn.write(buf)
            case TlsConn(conn) => conn.write(buf)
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
            case SocketConn(conn) => conn.localAddress
            case TlsConn(conn) => conn.socket.localAddress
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
    | GrpcSocketS(TcpServerSocket)
    | GrpcTlsS(TlsSocket)

    public func accept(): GRPCConn {
        return match(this) {
            case GrpcSocketS(server) => 
                let sock = server.accept()
                sock.quickAcknowledge = true
                sock.noDelay = true
                sock.keepAlive = SocketKeepAliveConfig(
                    interval: Duration.hour * 24,
                    count: 15
                )
                SocketConn(sock)
            case GrpcTlsS(server) => 
                server.handshake()
                TlsConn(server)
        }
    }

    public func accept(timeout: Duration): GRPCConn {
        return match(this) {
            case GrpcSocketS(server) => 
                let sock = server.accept(timeout: timeout)
                sock.quickAcknowledge = true
                sock.noDelay = true
                sock.keepAlive = SocketKeepAliveConfig(
                    interval: Duration.hour * 24,
                    count: 15
                )
                SocketConn(sock)
            case GrpcTlsS(server) => 
                server.handshake(timeout: timeout)
                TlsConn(server)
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
            case GrpcSocketS(server) => server.localAddress
            case GrpcTlsS(server) => server.localAddress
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

    public init(batchSize: Int64, conn: GRPCConnSocket, err!: GrpcError = NULL_ERR) {
        this.buf = Array<UInt8>(batchSize * 2, repeat: 0)
        this.batchSize = batchSize
        this.conn = conn
        this.err = err
    }

    public func write(src: Array<UInt8>): (Int64, GrpcError) {
        if (!this.err.isNull()) {
            return (0, this.err)
        }
        if (this.batchSize == 0) {
            try {
                this.conn.write(src)
            } catch (e: SocketException) {
                this.err = GrpcError(GrpcUnknown, e.toString())
            }
            return (src.size, this.err)
        }
        var num: Int64 = 0
        var err: GrpcError = NULL_ERR

        var bufferNum: Int64 = src.size
        while (bufferNum > 0) {
            var nn: Int64 = this.buf.size - this.offset
            if (nn > bufferNum) {
                nn = bufferNum
            }
            src.copyTo(this.buf, num, this.offset, nn)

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
            this.offset = 0
        } catch (e: Exception) {
            this.err = GrpcError(GrpcUnknown, e.toString())
        }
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



public func timeoutUnitToDuration(char: Rune): (Duration, Bool) {
    if (char == r'H') {
        return (Duration.hour, true)
    } else if (char == r'M') {
        return (Duration.minute, true)
    } else if (char == r'S') {
        return (Duration.second, true)
    } else if (char == r'm') {
        return (Duration.millisecond, true)
    } else if (char == r'u') {
        return (Duration.microsecond, true)
    } else if (char == r'n') {
        return (Duration.nanosecond, true)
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
    let char: Rune = Rune(UInt32(s[size - 1]))
    let (d, ok): (Duration, Bool) = timeoutUnitToDuration(char)
    if (!ok) {
        return (EMPTY_TIME, GrpcError(GrpcUnknown, "transport: timeout unit is not recognized: ${s}."))
    }

    let t: Int64 = Int64.parse(s[0..(size-1)])

    let maxHours: Int64 = Int64.Max / Int64(60 * 60 * 1000 * 1000 * 1000)
    if (d == Duration.hour && t > maxHours) {
        return (Duration.nanosecond * (Int64.Max), NULL_ERR)
    }
    return (d * t, NULL_ERR)
}

//Check whether the hdr should be propagated to the user visible metadata, even if it is classified as "reserved", as described above.
public func isWhitelistedHeader(hdr: String): Bool {
    return hdr == ":authority" || hdr == "user-agent"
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
