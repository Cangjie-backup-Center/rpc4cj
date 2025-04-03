/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars some util func.
 */
package rpc4cj.grpc

internal import std.time.*
internal import std.io.*
internal import std.net.*
internal import std.math.*
internal import stdx.net.tls.*
internal import stdx.net.http.*
internal import std.sync.*
internal import std.collection.*
internal import std.random.*
internal import stdx.compress.zlib.*
internal import stdx.encoding.base64.*

internal import protobuf.*

internal import rpc4cj.http2.buffer.SyncQueue
internal import rpc4cj.http2.http.H2Response
internal import rpc4cj.http2.http.H2Request
internal import rpc4cj.http2.proto.H2ClientConn
internal import rpc4cj.http2.proto.H2Transport
internal import rpc4cj.http2.tcp.SyncSockClient

internal import rpc4cj.exceptions.*
internal import rpc4cj.util.*
internal import rpc4cj.transport.*
internal import rpc4cj.buffer.*

/* let member COMPRESSION_NONE type is UInt8 */
let COMPRESSION_NONE: UInt8 = 0 // no compression
/* let member COMPRESSION_MADE type is UInt8 */
let COMPRESSION_MADE: UInt8 = 1 // compressed
/* let member PAYLOAD_LEN type is UInt32 */
let PAYLOAD_LEN: UInt32 = 1
/* let member SIZE_LEN type is UInt32 */
let SIZE_LEN: UInt32    = 4

/*
 * The class is CallInfo
 * @author chenshushen
 * @since 0.30.4
 */
public class CallInfo {
    /* var member compressorType type is String */
    var compressorType: String = ""
    /* var member failFast type is Bool */
    var failFast: Bool = false
    /* var member maxReceiveMessageSize type is Int64 */
    var maxReceiveMessageSize: Int64 = 0
    /* var member maxSendMessageSize type is Int64 */
    var maxSendMessageSize: Int64 = 0
    /* var member contentSubtype type is String */
    var contentSubtype: String = ""
    /* var member maxRetryRPCBufferSize type is Int64 */
    var maxRetryRPCBufferSize: Int64 = 0
    /* var member codec type is BaseCodec */
    var codec: BaseCodec = BaseCodec()
    var creds: Option<PerRPCCredentials> = None
}

/*
 * The interface is CallOption
 * @author chenshushen
 * @since 0.30.4
 */
public interface CallOption {
    /*
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    func before(c: CallInfo): Unit

    /**
     * The Function is after
     *
     * @param c of CallInfo
     * @param attempt of ClientStreamAttempt
     *
     * @return Type of Unit
     */
    func after(attempt: ClientStream): Unit
}

/*
 * The Function is encode
 *
 * @param bc of BaseCodec
 * @param msg of Any
 *
 * @return Type of ArrayList<Byte>
 */
func encode(bc: BaseCodec, msg: Any): Array<Byte> {
    var data = bc.marshal((msg as MessageLite).getOrThrow())
    if (data.size > Int64(UInt32.Max)) {
        throw Exception("message too large")
    }
    return data
}

/*
 * The Function is msgHeader
 *
 * @param data of Array<Byte>
 *
 * @return Type of (Array<Byte>, Array<Byte>)
 */
func msgHeader(data: Array<Byte>): (Array<Byte>, Array<Byte>) {
    let hdr: Array<Byte> = Array<Byte>(Int64(HEADER_LEN), repeat: 0)
    hdr[0] = COMPRESSION_NONE
    let s: Int64 = data.size
    hdr[1] = UInt8((s >> 24) & 0xff)
    hdr[2] = UInt8((s >> 16) & 0xff)
    hdr[3] = UInt8((s >> 8) & 0xff)
    hdr[4] = UInt8(s & 0xff)
    return (hdr, data)
}

/*
 * The Function is maxCallRecvMsgSize
 *
 * @param bytes of Int64
 *
 * @return Type of CallOption
 */
public func maxCallRecvMsgSize(bytes: Int64): CallOption {
    return MaxRecvMsgSizeCallOption(bytes)
}

/*
 * The class is MaxRecvMsgSizeCallOption inherited from CallOption
 * @author chenshushen
 * @since 0.30.4
 */
class MaxRecvMsgSizeCallOption <: CallOption{
    /* var member maxRecvMsgSize type is Int64 */
    var maxRecvMsgSize: Int64

    /*
     * The Function is init constructor
     *
     * @param maxRecvMsgSize of Int64
     */
    init (maxRecvMsgSize: Int64) {
        this.maxRecvMsgSize = maxRecvMsgSize
        before(CallInfo())
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.maxReceiveMessageSize = maxRecvMsgSize
    }

    /**
     * The Function is after
     *
     * @param c of CallInfo
     * @param attempt of ClientStreamAttempt
     *
     * @return Type of Unit
     */
    public func after(attempt: ClientStream): Unit {attempt}
}

/*
 * The Function is callCustomCodec
 *
 * @param codec of BaseCodec
 *
 * @return Type of CallOption
 */
public func callCustomCodec(codec: BaseCodec): CallOption {
    return CustomCodecCallOption(codec)
}

/*
 * The class is CustomCodecCallOption inherited from CallOption
 * @author chenshushen
 * @since 0.30.4
 */
class CustomCodecCallOption <: CallOption {
    var codec: BaseCodec

    /*
     * The Function is init constructor
     *
     * @param codec of BaseCodec
     */
    init (codec: BaseCodec) {
        this.codec = codec
        before(CallInfo())
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.codec = this.codec
    }
    /**
     * The Function is after
     *
     * @param c of CallInfo
     * @param attempt of ClientStreamAttempt
     *
     * @return Type of Unit
     */
    public func after(attempt: ClientStream): Unit {attempt}
}

/**
 * The Function is CallContentSubtype
 *
 * @param contentSubtype of String
 *
 * @return Type of CallOption
 */
public func CallContentSubtype(contentSubtype: String): CallOption {
    return ContentSubtypeCallOption(contentSubtype.toAsciiLower())
}

class ContentSubtypeCallOption <: CallOption {
    private var contentSubtype: String

    /*
     * The Function is init constructor
     *
     * @param contentSubtype of String
     */
    init(contentSubtype: String) {
        this.contentSubtype = contentSubtype
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.contentSubtype = this.contentSubtype
    }

    /**
     * The Function is after
     *
     * @param attempt of ClientStream
     *
     * @return Type of Unit
     */
    public func after(_: ClientStream): Unit {}
}

/**
 * The Function is failFast
 *
 * @param failFast of Bool
 *
 * @return Type of CallOption
 */
public func failFast(failFast: Bool): CallOption {
    return FailFastCallOption(failFast)
}

class FailFastCallOption <: CallOption {
    private var failFast: Bool

    /*
     * The Function is init constructor
     *
     * @param failFast of Bool
     */
    init(failFast: Bool) {
        this.failFast = failFast
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.failFast = this.failFast
    }

    /**
     * The Function is after
     *
     * @param attempt of ClientStream
     *
     * @return Type of Unit
     */
    public func after(attempt: ClientStream): Unit {attempt}
}

/**
 * The Function is forceCodec
 *
 * @param codec of BaseCodec
 *
 * @return Type of CallOption
 */
public func forceCodec(codec: BaseCodec): CallOption {
    return ForceCodecCallOption(codec)
}

class ForceCodecCallOption <: CallOption {
    private var codec: BaseCodec

    /*
     * The Function is init constructor
     *
     * @param codec of BaseCodec
     */
    init(codec: BaseCodec) {
        this.codec = codec
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.codec = this.codec
    }

    /**
     * The Function is after
     *
     * @param attempt of ClientStream
     *
     * @return Type of Unit
     */
    public func after(attempt: ClientStream): Unit {attempt}
}

/**
 * The Function is maxCallSendMsgSize
 *
 * @param bytes of Int64
 *
 * @return Type of CallOption
 */
public func maxCallSendMsgSize(bytes: Int64): CallOption {
    return MaxSendMsgSizeCallOption(bytes)
}

class MaxSendMsgSizeCallOption <: CallOption{
    var maxSendMessageSize: Int64

    /*
     * The Function is init constructor
     *
     * @param maxSendMessageSize of Int64
     */
    init (maxSendMessageSize: Int64) {
        this.maxSendMessageSize = maxSendMessageSize
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.maxSendMessageSize = this.maxSendMessageSize
    }

    /**
     * The Function is after
     *
     * @param attempt of ClientStream
     *
     * @return Type of Unit
     */
    public func after(_: ClientStream): Unit {}
}

/**
 * The Function is maxRetryRPCBufferSize
 *
 * @param bytes of Int64
 *
 * @return Type of CallOption
 */
public func maxRetryRPCBufferSize(bytes: Int64): CallOption {
    return MaxRetryRPCBufferSizeCallOption(bytes)

    
}

class MaxRetryRPCBufferSizeCallOption <: CallOption {
    private var maxRetryRPCBufferSize: Int64

    /*
     * The Function is init constructor
     *
     * @param maxRetryRPCBufferSize of Int64
     */
    init (maxRetryRPCBufferSize: Int64) {
        this.maxRetryRPCBufferSize = maxRetryRPCBufferSize
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.maxRetryRPCBufferSize = this.maxRetryRPCBufferSize
    }

    /**
     * The Function is after
     *
     * @param attempt of ClientStream
     *
     * @return Type of Unit
     */
    public func after(_: ClientStream): Unit {}
}

/**
 * The Function is useCompressor
 *
 * @param name of String
 *
 * @return Type of CallOption
 */
public func useCompressor(name: String): CallOption {
    return CompressorCallOption(name)
}

class CompressorCallOption <: CallOption {
    private var compressorType: String

    /*
     * The Function is init constructor
     *
     * @param compressorType of String
     */
    init (compressorType: String) {
        this.compressorType = compressorType
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.compressorType = this.compressorType
    }

    /**
     * The Function is after
     *
     * @param attempt of ClientStream
     *
     * @return Type of Unit
     */
    public func after(_: ClientStream): Unit {}
}


/**
 * The Function is waitForReady
 *
 * @param waitForReady of Bool
 *
 * @return Type of CallOption
 */
public func waitForReady(waitForReady: Bool): CallOption {
    return FailFastCallOption(waitForReady)
}

/**
 * The Function is perRPCCredentials
 *
 * @param creds of PerRPCCredentials
 *
 * @return Type of CallOption
 */
public func perRPCCredentials(creds: PerRPCCredentials): CallOption {
    return PerRPCCredsCallOption(creds)
}

class PerRPCCredsCallOption <: CallOption  {
    private var creds: PerRPCCredentials

    /*
     * The Function is init constructor
     *
     * @param creds of PerRPCCredentials
     */
    init (creds: PerRPCCredentials) {
        this.creds = creds
    }

    /**
     * The Function is before
     *
     * @param c of CallInfo
     *
     * @return Type of Unit
     */
    public func before(c: CallInfo): Unit {
        c.creds = this.creds
    }

    /**
     * The Function is after
     *
     * @param attempt of ClientStream
     *
     * @return Type of Unit
     */
    public func after(attempt: ClientStream): Unit {attempt}
}