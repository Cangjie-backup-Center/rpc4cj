/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package rpc4cj.transport

var goAwayPing: Ping = Ping(data: [1, 6, 1, 8, 0, 3, 3, 9])

let maxPingStrikes: Int64 = 2
let defaultPingTimeout: Duration = Duration.hour * (2)

public class GRPCConnSocket {

    protected var idleConnTimeout: Duration = Duration.second
    protected var idleReadTimeout: Duration = Duration.second
    protected var idleWriteTimeout: Duration = Duration.second
    protected var hasTimeOut: Bool = false

    protected var conn: GRPCConn

    public init(conn: GRPCConn) {
        this.conn = conn
    }

    /*
     * Set the read/write deadline associated with the connection.
     * This is equivalent to calling SetReadDeadline and SetWriteDeadline.
     */
    public func setDeadline(time: Duration): Unit {
        if(time < Duration.nanosecond*(1)) {
            this.hasTimeOut = false
        } else {
            this.hasTimeOut = true
            this.idleConnTimeout = time
            this.idleReadTimeout = time
            this.idleWriteTimeout = time
        }
    }

    public func read(buffer: Array<Byte>): Int64 {
        if (this.hasTimeOut) {
            return this.conn.read(buffer, idleConnTimeout)
        }
        return this.conn.read(buffer)
    }

    public func write(buffer: Array<Byte>): Unit {
        if (this.hasTimeOut) {
            this.conn.write(buffer, idleConnTimeout)
        } else {
            this.conn.write(buffer)
        }
    }

    public func close(): Unit {
        this.conn.close()
    }

    public func getLocalAddr(): SocketAddress {
        this.conn.getLocalAddr()
    }

    public func getRemoteAddr(): SocketAddress {
        this.conn.getRemoteAddr()
    }

}


public class GRPCServerSocket <: Hashable & Equatable<GRPCServerSocket> {

    protected var idleConnTimeout: Duration = Duration.second
    protected var idleReadTimeout: Duration = Duration.second
    protected var idleWriteTimeout: Duration = Duration.second
    protected var hasTimeOut: Bool = false

    protected var acceptSockets: ArrayList<GRPCConn> = ArrayList<GRPCConn>(512)

    public var ss: GRPCServer

    public init(ss: GRPCServer) {
        this.ss = ss
        this.setTCP()
    }

    func setTCP(): Unit {
        match(this.ss) {
            case GrpcSocketS(_) =>
            ()
            case GrpcTlsS(_) => ()
        }
    }

    public func hashCode(): Int64 {
        return (31 << 2) + this.ss.toString().hashCode()
    }

    public operator func ==(that: GRPCServerSocket): Bool {
        return refEq(this, that) || this.ss.toString() == that.ss.toString()
    }

    public operator func !=(that: GRPCServerSocket): Bool {
        return !refEq(this, that) && this.ss.toString() != that.ss.toString()
    }

    public func setDeadline(time: Duration): Unit {
        if(time < Duration.nanosecond*(1)) {
            this.hasTimeOut = false
        } else {
            this.hasTimeOut = true
            this.idleConnTimeout = time
            this.idleReadTimeout = time
            this.idleWriteTimeout = time
        }
    }

    public func accept(): GRPCConn {
        let conn: GRPCConn = if (this.hasTimeOut) {
            this.ss.accept(idleConnTimeout)
        } else {
            this.ss.accept()
        }
        this.acceptSockets.append(conn)
        return conn
    }

    public func getAddr(): SocketAddress {
        this.ss.getAddr()
    }

    public func isClosed(): Unit {
        this.ss.isClosed()
    }

    public func close(): Unit {
        for (socket in this.acceptSockets) {
            socket.close()
        }
        this.acceptSockets.clear()
        this.ss.close()
    }
}
