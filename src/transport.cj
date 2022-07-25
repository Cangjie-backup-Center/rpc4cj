/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import collection.*


type GoAwayReason = UInt8

let GOAWAY_INVALID: UInt8 = 0
let GOAWAY_NOREASON: UInt8 = 1
let GOAWAY_TOOMANYPINGS: UInt8 = 2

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

    func Write(target: String, hdr: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8> {
        return Http2Client().Write(target,hdr,data)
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
}

class ConnectOptions {
    var userAgent: String = ""
    var failOnNonTempDialError: Bool = false
    var readBufferSize: Int64 = 0
    var initialWindowSize: Int32 = 0
    var initialConnWindowSize: Int32 = 0
}