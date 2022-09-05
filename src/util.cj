/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars some util func.
 */
package grpc

from std import collection.*
from std import math.*

/* let member COMPRESSION_NONE type is UInt8 */
let COMPRESSION_NONE: UInt8 = 0 // no compression
/* let member COMPRESSION_MADE type is UInt8 */
let COMPRESSION_MADE: UInt8 = 1 // compressed
/* let member PAYLOAD_LEN type is UInt32 */
let PAYLOAD_LEN: UInt32 = 1
/* let member SIZE_LEN type is UInt32 */
let SIZE_LEN: UInt32    = 4
/* let member HEADER_LEN type is UInt32 */
let HEADER_LEN: UInt32  = PAYLOAD_LEN + SIZE_LEN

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
func encode(bc: BaseCodec, msg: Any): ArrayList<Byte> {
    var data = bc.marshal(msg)
    if (data.size() > Int64(UInt32.Max)) {
        throw Exception("message too large")
    }
    return data
}

/*
 * The Function is msgHeader
 *
 * @param data of ArrayList<Byte>
 *
 * @return Type of (ArrayList<Byte>, ArrayList<Byte>)
 */
func msgHeader(data: ArrayList<Byte>): (ArrayList<Byte>, ArrayList<Byte>) {
    var hdr = ArrayList<Byte>(Int64(HEADER_LEN))
    hdr.append(COMPRESSION_NONE)
    var s = data.size()
    hdr.append(UInt8(s >> 24))
    hdr.append(UInt8(s >> 16))
    hdr.append(UInt8(s >> 8))
    hdr.append(UInt8(s))
    return (hdr, data)
}

/*
 * The Function is handleTarget
 *
 * @param target of String
 *
 * @return Type of (String, UInt16)
 */
func handleTarget(target: String): (String, UInt16) {
    var ipaddress = target.split('/')[0]
    var address = ipaddress.split(':')
    return (address[0].toString(), parseUInt16(address[1].toString()).getOrThrow())
}

/*
 * The Function is handleData
 *
 * @param hdr of ArrayList<Byte>
 * @param data of ArrayList<Byte>
 *
 * @return Type of StringStream
 */
func handleData(hdr: ArrayList<Byte>, data: ArrayList<Byte>): ByteArrayStream {
    var grpcHdr: Array<UInt8> = Array<UInt8>(hdr)
    var grpcData: Array<UInt8> = Array<UInt8>(data)
    var ss: ByteArrayStream = ByteArrayStream()
    ss.write(grpcHdr)
    ss.write(grpcData)
    return ss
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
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
    public func after(attempt: ClientStream): Unit {}
}