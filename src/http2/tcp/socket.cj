/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.http2.tcp

internal import std.net.*
internal import std.collection.*
internal import std.sync.*
internal import std.time.*
internal import std.io.*
internal import stdx.net.tls.*
internal import rpc4cj.http2.frame.*
internal import rpc4cj.http2.buffer.*

public enum SockServer <: Hashable & Equatable<SockServer> {
    | SocketS(TcpServerSocket)
    | TlsS(TcpServerSocket)

    public prop socketServer: TcpServerSocket {
        get() {
            match (this) {
                case SocketS(s) => s
                case TlsS(t) => t
            }
        }
    }

    public static func build(t: TcpServerSocket): SockServer {
        return SockServer.TlsS(t)
    }

    // public static func build(t: ServerSocket): SockServer {
    //     return SockServer.SocketS(t)
    // }

    public func close(): Unit {
        return match (this) {
            case SocketS(server) => server.close()
            case TlsS(server) => server.close()
        }
    }

    public func isClosed(): Bool {
        return match (this) {
            case SocketS(server) => server.isClosed()
            case TlsS(server) => server.isClosed()
        }
    }

    public func hashCode(): Int64 {
        return match (this) {
            case SocketS(v) => v.toString().hashCode() << 16 | Int64((v.localAddress as IPSocketAddress).getOrThrow().port)
            case TlsS(v) => v.toString().hashCode() << 16 | Int64((v.localAddress as IPSocketAddress).getOrThrow().port)
        }
    }

    public operator func ==(that: SockServer): Bool {
        return match ((this, that)) {
            case (SocketS(n), SocketS(m)) =>
                if ((n.localAddress as IPSocketAddress).getOrThrow().port != (m.localAddress as IPSocketAddress).getOrThrow().port) {
                    return false
                }
                if (n.localAddress != m.localAddress) {
                    return false
                }
                return true
            case (TlsS(n), TlsS(m)) =>
                if ((n.localAddress as IPSocketAddress).getOrThrow().port != (m.localAddress as IPSocketAddress).getOrThrow().port) {
                    return false
                }
                if (n.localAddress != m.localAddress) {
                    return false
                }
                return true
            case (SocketS(_), TlsS(_)) => false
            case (TlsS(_), SocketS(_)) => false
        }
    }

    public operator func !=(that: SockServer): Bool {
        return !(this == that)
    }
}


public enum SockClient {
    | SocketC(StreamingSocket)
    | TlsC(TlsSocket)
}

// buffered write Socket
public class SyncSockClient <: OutputStream {
    private let readLock = ReentrantMutex()
    private let writeLock = ReentrantMutex()
    private let fe = FramesEncoder()
    private let writeBuff : BufferedOutputStream<StreamingSocket>

    private let socketConn: SockClient
    public init(sock: StreamingSocket) {
        this.socketConn = SocketC(sock)
        this.writeBuff = BufferedOutputStream<StreamingSocket>(sock, 1024)
    }

    public init(sock: TlsSocket) {
        this.socketConn = TlsC(sock)
        this.writeBuff = BufferedOutputStream<StreamingSocket>(sock, 1024)
    }

    public prop socket: StreamingSocket {
        get() {
            match (socketConn) {
                case SocketC(s) => s
                case TlsC(t) => t.socket
            }
        }
    }

    public prop sockClient: SockClient {
        get() {
            return this.socketConn
        }
    }

    public prop remoteAddress: SocketAddress {
        get() {
            match (socketConn) {
                case SocketC(s) => s.remoteAddress
                case TlsC(t) => t.socket.remoteAddress
            }
        }
    }

    public static func build(t: TlsSocket): SyncSockClient {
        return SyncSockClient(t)
    }

    public static func build(t: StreamingSocket): SyncSockClient {
        return SyncSockClient(t)
    }

    public func read(buffer: Array<Byte>): Int64 {
        synchronized(readLock) {
            return match (socketConn) {
                case SocketC(conn) => conn.read(buffer)
                case TlsC(conn) => conn.read(buffer)
            }
        }
    }

    public func read(buffer: Array<Byte>, _: Duration): Int64 {
        synchronized(readLock) {
            return match (socketConn) {
                case SocketC(conn) => conn.read(buffer)
                case TlsC(conn) => conn.read(buffer)
            }
        }
    }

    public func write(buffer: Array<Byte>): Unit {
        synchronized(writeLock) {
            return match (socketConn) {
                case SocketC(_) => this.writeBuff.write(buffer)
                case TlsC(_) => this.writeBuff.write(buffer)
            }
        }
    }

    public func write(frame: Http2Frame): Unit {
        synchronized(writeLock) {
            getUInt8FromFrames(frame)
        }
    }
    
    public func writeAndFlush(buffer: Array<Byte>): Unit {
        synchronized(writeLock) {
            this.writeBuff.flush()
            return match (socketConn) {
                case SocketC(conn) => conn.write(buffer)
                case TlsC(conn) => conn.write(buffer)
            }
        }
    }

    public func writeAndFlush(frame: Http2Frame): Unit {
        synchronized(writeLock) {
            getUInt8FromFrames(frame)
            this.writeBuff.flush()
        }
    }

    func getUInt8FromFrames(frame: Http2Frame): Unit {
        func callback(bb: RpcByteBuffer): Unit {
            this.write(ByteBufferToArray(bb))
        }
        fe.encodeFrame(frame, callback)
    }
    
    public func close(): Unit {
        return match (socketConn) {
            case SocketC(conn) => conn.close()
            case TlsC(conn) => conn.close()
        }
    }

    public func flush() {
        synchronized(writeLock) {
            this.writeBuff.flush()
        }
    }
}

