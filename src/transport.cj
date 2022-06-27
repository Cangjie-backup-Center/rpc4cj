/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import collection.*

/*
 * The class is TransportStream
 * @author chenshushen
 * @since 0.29.3
 */
class TransportStream {
    init() {}
    var id: UInt32 = 0
    var wq: WriteQuota = WriteQuota(0)
}

/*
 * The class is ClientTransport
 * @author chenshushen
 * @since 0.29.3
 */
class ClientTransport {
    init() {}
    func Write(s: TransportStream, hdr: ArrayList<Byte>, data: ArrayList<Byte>) {
        Http2Client.Write(s,hdr,data)
    }
}

/*
 * The class is WriteQuota
 * @author chenshushen
 * @since 0.29.3
 */
class WriteQuota {
    var quota: Int32
    var ch: Int32 = 0
    var done: Int32 = 0

    /**
     * The Function is init constructor
     *
     * @param quota of Int32
     * @since 0.29.3
     */
    public init(quota: Int32) {
        this.quota = quota
    }

    /**
     * The Function is get
     *
     * @param sz of Int32
     * @since 0.29.3
     */
    public func get(sz: Int32) {
        while(true) {
            if (quota > 0) {
                quota -sz
                break
            }
            if (quota <- ch) {
                continue
            }
            if (quota <- done) {
                throw Exception("error stream")
            }
        }
    }
}