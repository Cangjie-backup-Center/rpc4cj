package http2.tcp

from std import socket.*
from std import collection.*
from std import sync.*
from std import time.*
from std import io.*
from net import tls.*
import http2.frame.*
import http2.utils.*
import http2.buffer.*

public enum SockServer <: Hashable & Equatable<SockServer> {
    | SocketS(SocketServer)
    | TlsS(TlsSocketServer)

    public prop let socketServer: SocketServer {
        get() {
            match (this) {
                case SocketS(s) => s
                case TlsS(t) => t.socketServer
            }
        }
    }

    public static func build(t: TlsSocketServer): SockServer {
        return SockServer.TlsS(t)
    }

    public static func build(t: SocketServer): SockServer {
        return SockServer.SocketS(t)
    }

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
            case SocketS(v) => v.toString().hashCode() << 16 | Int64(v.port)
            case TlsS(v) => v.toString().hashCode() << 16 | Int64(v.port)
        }
    }

    public operator func ==(that: SockServer): Bool {
        return match ((this, that)) {
            case (SocketS(n), SocketS(m)) =>
                if (n.port != m.port) {
                    return false
                }
                if (n.address != m.address) {
                    return false
                }
                return true
            case (TlsS(n), TlsS(m)) =>
                if (n.port != m.port) {
                    return false
                }
                if (n.address != m.address) {
                    return false
                }
                return true
            case (SocketS(n), TlsS(m)) => false
            case (TlsS(n), SocketS(m)) => false
        }
    }

    public operator func !=(that: SockServer): Bool {
        return !(this == that)
    }
}


public enum SockClient {
    | SocketC(Socket)
    | TlsC(TlsSocket)
}

// buffered write Socket
public class SyncSockClient <: OutputStream {
    private let readLock = ReentrantMutex()
    private let writeLock = ReentrantMutex()
    private let fe = FramesEncoder()
    private let writeBuff : BufferedOutputStream 

    private let socketConn: SockClient
    public init(sock: Socket) {
        this.socketConn = SocketC(sock)
        this.writeBuff = BufferedOutputStream(sock, 1024)
    }

    public init(sock: TlsSocket) {
        this.socketConn = TlsC(sock)
        this.writeBuff = BufferedOutputStream(sock, 1024)
    }

    public prop let socket: Socket {
        get() {
            match (socketConn) {
                case SocketC(s) => s
                case TlsC(t) => t.socket
            }
        }
    }

    public prop let sockClient: SockClient {
        get() {
            return this.socketConn
        }
    }

    public prop let remoteAddress: SocketAddress {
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

    public static func build(t: Socket): SyncSockClient {
        return SyncSockClient(t)
    }

    @fastCall
    public func read(buffer: Array<Byte>): Int64 {
        synchronized(readLock) {
            return match (socketConn) {
                case SocketC(conn) => conn.read(buffer)
                case TlsC(conn) => conn.read(buffer)
            }
        }
    }

    @fastCall
    public func read(buffer: Array<Byte>, timeout: Duration): Int64 {
        synchronized(readLock) {
            return match (socketConn) {
                case SocketC(conn) => conn.read(buffer, timeout)
                case TlsC(conn) => conn.read(buffer)
            }
        }
    }

    public func write(buffer: Array<Byte>): Unit {
        synchronized(writeLock) {
            return match (socketConn) {
                case SocketC(conn) => this.writeBuff.write(buffer)
                case TlsC(conn) => this.writeBuff.write(buffer)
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
        func callback(bb: ByteBuffer): Unit {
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

