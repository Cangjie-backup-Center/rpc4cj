/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the TransportStream class.
 */
package rpc4cj.grpc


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
     * @param hdr of Array<Byte>
     * @param data of Array<Byte>
     *
     * @return Type of Array<UInt8>
     */
    func write(target: String, h2conn: H2ClientConn, hdr: Array<Byte>, data: Array<Byte>,md: MetaData): Array<UInt8> {
        return Http2Client().write(target, h2conn, hdr, data, md.md)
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