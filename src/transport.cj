/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the TransportStream class.
 */
package grpc

from std import collection.*


type GoAwayReason = UInt8

/* let member GOAWAY_INVALID type is UInt8 */
let GOAWAY_INVALID: UInt8 = 0
/* let member GOAWAY_NOREASON type is UInt8 */
let GOAWAY_NOREASON: UInt8 = 1
/* let member GOAWAY_TOOMANYPINGS type is UInt8 */
let GOAWAY_TOOMANYPINGS: UInt8 = 2

/*
 * The class is TransportStream
 * @author chenshushen
 * @since 0.30.4
 */
class TransportStream {
    /*
     * The Function is init constructor
     *
     */
    init() {}
    /* var member id type is UInt32 */
    var id: UInt32 = 0
    /* var member wq type is WriteQuota */
    var wq: WriteQuota = WriteQuota(0)
}

/*
 * The class is ClientTransport
 * @author chenshushen
 * @since 0.30.4
 */
class ClientTransport {
    /*
     * The Function is init constructor
     *
     */
    init() {}

    /*
     * The Function is Write
     *
     * @param target of String
     * @param hdr of ArrayList<Byte>
     * @param data of ArrayList<Byte>
     *
     * @return Type of ArrayList<UInt8>
     */
    func Write(target: String, hdr: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8> {
        return Http2Client().Write(target,hdr,data)
    }
}

/*
 * The class is WriteQuota
 * @author chenshushen
 * @since 0.30.4
 */
class WriteQuota {
    /* var member quota type is Int32 */
    var quota: Int32
    /* var member ch type is Int32 */
    var ch: Int32 = 0
    /* var member done type is Int32 */
    var done: Int32 = 0

    /**
     * The Function is init constructor
     *
     * @param quota of Int32
     */
    public init(quota: Int32) {
        this.quota = quota
    }
}

/*
 * The class is ConnectOptions
 * @author chenshushen
 * @since 0.30.4
 */
class ConnectOptions {
    /* var member userAgent type is String */
    var userAgent: String = ""
    /* var member failOnNonTempDialError type is Bool */
    var failOnNonTempDialError: Bool = false
    /* var member readBufferSize type is Int64 */
    var readBufferSize: Int64 = 0
    /* var member initialWindowSize type is Int32 */
    var initialWindowSize: Int32 = 0
    /* var member initialConnWindowSize type is Int32 */
    var initialConnWindowSize: Int32 = 0
    /* var member writeBufferSize type is Int64 */
    var writeBufferSize: Int64 = 0
    /* var member useProxy type is Bool */
    var useProxy: Bool = false
    /* var member maxHeaderListSize type is UInt32 */
    var maxHeaderListSize: UInt32 = 0
    /* var member transportCredentials type is TransportCredentials */
    var transportCredentials: TransportCredentials = InsecureTC()
}