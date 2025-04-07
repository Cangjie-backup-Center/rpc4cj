/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the Http2ConnPool class.
 */
package rpc4cj.http2.proto

internal import std.log.*
/* 
 * The sender is allowed to notify the remote endpoint of the maximum size of the header compression table used to decode the header block in octets. 
 * The encoder can select any size equal to or less than this value by using a signal specific to the header compression format within the header block (see COMPRESSION). 
 * The initial value is 4096 octets.
 */
let initialHeaderTableSize: Int64 = 4096
/* 
 * This setting can be used to disable server push (Section 8.2). 
 * If the endpoint receives this parameter and it is set to 0, 
 * the endpoint must not send PUSH_ PROMISE frame. 
 * The endpoint that has set this parameter to 0 and confirmed it must be PUSH_ Receive PROMISE frame as PROTOCOL_ ERROR type connection error (Section 5.4.1). 
 * The initial value is 1, 
 * which means the server is allowed to push. Any value other than 0 or 1 must be considered PROTOCOL_ ERROR type connection error (Section 5.4.1).
 */
let initEnablePush: Int64 = 0
/* 
 * Indicates the maximum number of concurrent streams allowed by the sender. 
 * This limit is directional: it applies to the number of flows that the sender allows the receiver to create. 
 * When initializing, there is no limit to this value. 
 * It is recommended that this value should not be less than 100 to avoid unnecessarily limiting parallelism. 
 * When SETTINGS_ MAX_ CONCURRENT_ The value 0 of STREAMS should not be treated as a special value by the endpoint. 
 * A value of zero does prevent the creation of new streams; 
 * However, it also applies to any limit on the exhaustion of activated streams. 
 * The server should only set a zero value for short connections; 
 * If the server does not want to accept requests, it is more appropriate to close the connection.
 */
let defaultMaxConcurrentStreams = 100
/* 
 * Indicates the sender's initial window size (in octets), which is used for stream level flow control. 
 * The initial value is 2 ^ 16-1 (65535) octets. This setting affects the window size of all streams (see section 6.9.2). 
 * Values higher than the maximum flow control window size of 2 ^ 31-1 must be considered FLOW_ CONTROL_ ERROR type connection error (Section 5.4.1).
 */

let globalinitialWindowSize: Int64 = 65535 // 6.9.2 Initial Flow Control Window Size

/* 
 * Indicates the size of the maximum frame payload that the sender is willing to receive (in octets). 
 * The initial value is 2 ^ 14 (16384) octets. 
 * The value of the endpoint broadcast must be between this initial value and the maximum allowed frame size (2 ^ 24-1 or 16777215 octets), including both.
 * Values outside this range must be considered PROTOCOL_ ERROR type connection error (Section 5.4.1).
 */
let initialMaxFrameSize: Int64 = 16384

/* 
 * This notification setting notifies the peer in the form of eight bytes, 
 * and the sender is prepared to accept the maximum size of the header list. 
 * The value is based on the uncompressed size of the header field, 
 * including the name and value length of octets plus the cost of 32 octets for each header field. 
 * For any given request, the lower limit below the recommended value can be enforced. 
 * The initial value of this setting is unlimited.
 */
let initialMaxHeadListSize = 1048896

/**
 * The class is H2Config
 * @author liyanqing14
 * @since 0.29.3
 */
public class H2Config {
    private var headerTableSize: Int64
    private var enablePush: Int64
    private var maxConcurrentStreams: Int64
    private var initialWindowSize: Int64
    private var maxFrameSize: Int64
    private var maxHeaderListSize: Int64

    public mut prop HEADER_TABLE_SIZE: Int64 {
        get() {
            return headerTableSize
        }
        set(v) {
            if (v > 0) {
                headerTableSize = v
            } else {
                throw Exception()
            }
        }
    }

    public mut prop ENABLE_PUSH: Int64 {
        get () {
            return enablePush
        }
        set (v) {
            if (v == 0 || v == 1) {
                enablePush = v
            } else {
                throw ProtocolErrorException("Any value other than 0 or 1 must be considered PROTOCOL_ ERROR type connection error (Section 5.4.1).")  //
            }
        }
    }
    
    // The value of 0 is prohibit the creation of new streams
    public mut prop MAX_CONCURRENT_STREAMS: Int64 {
        get () {
            return maxConcurrentStreams
        }
        set (v) {
            if (v >= 0) {
                maxConcurrentStreams = v
            } else {
                throw ProtocolErrorException()
            }
        }
    }

    public mut prop INITIAL_WINDOW_SIZE: Int64 {
        get () {
            return initialWindowSize
        }
        set (v) {
            if (v >= 0 && v <= Int64(Int32.Max)) {
                initialWindowSize = v
            } else {
                throw FlowControlErrorException()
            }
        }
    }

    public mut prop MAX_FRAME_SIZE: Int64 {
        get () {
            return maxFrameSize
        }
        set (v) {
            if (v > 16777215 || v < 16384) {
                throw ProtocolErrorException("The value of the endpoint broadcast must be between this initial value and the maximum allowed frame size (2 ^ 24-1 or 16777215 octets), including both. Values outside this range must be considered PROTOCOL_ ERROR type connection error (Section 5.4.1).")
            }
            maxFrameSize = v
        }
    }

    public mut prop MAX_HEADER_LIST_SIZE: Int64 {
        get () {
            return maxHeaderListSize
        }
        set (v) {
            if (v > 0) {
                maxHeaderListSize = v
            } else {
                throw ProtocolErrorException()
            }
        }
    }

    public init (){
        this.headerTableSize = initialHeaderTableSize
        this.enablePush = 1
        this.maxConcurrentStreams = defaultMaxConcurrentStreams
        this.initialWindowSize = globalinitialWindowSize
        this.maxFrameSize = initialMaxFrameSize
        this.maxHeaderListSize = initialMaxHeadListSize
    }

    public init(headerTableSize: Int64, enablePush: Int64, maxConcurrentStreams: Int64, initialWindowSize: Int64, maxFrameSize: Int64, maxHeaderListSize: Int64) {
        this.headerTableSize = if (headerTableSize > 0) {
            headerTableSize
        } else {
            throw Exception()
        }
        this.enablePush = if (enablePush == 0 || enablePush == 1) {
            enablePush
        } else {
            throw ProtocolErrorException("Any value other than 0 or 1 must be considered PROTOCOL_ ERROR type connection error (Section 5.4.1).")  //
        }
        this.maxConcurrentStreams = if (maxConcurrentStreams >= 0) {
            maxConcurrentStreams
        } else {
            throw ProtocolErrorException()
        }
        this.initialWindowSize = if (initialWindowSize >= 0 && initialWindowSize <= Int64(Int32.Max)) {
            initialWindowSize
        } else {
            throw FlowControlErrorException()
        }
        this.maxFrameSize = if (maxFrameSize > 16777215 || maxFrameSize < 16384) {
            throw ProtocolErrorException("The value of the endpoint broadcast must be between this initial value and the maximum allowed frame size (2 ^ 24-1 or 16777215 octets), including both. Values outside this range must be considered PROTOCOL_ ERROR type connection error (Section 5.4.1).")
        }else {
            maxFrameSize
        }
        this.maxHeaderListSize = if (maxHeaderListSize > 0) {
            maxHeaderListSize
        } else {
            throw ProtocolErrorException()
        }
    }

    public operator func [](key: Int64, value!: Int64): Unit{
        match (key) {
            case 0x01 => this.HEADER_TABLE_SIZE = value
            case 0x02 => this.ENABLE_PUSH = value
            case 0x03 => this.MAX_CONCURRENT_STREAMS = value
            case 0x04 => this.INITIAL_WINDOW_SIZE = value
            case 0x05 => this.MAX_FRAME_SIZE = value
            case 0x06 => this.MAX_HEADER_LIST_SIZE = value
            case _ => throw ProtocolErrorException()
        }
    } 

    public operator func [](key: Int64): Int64 {
        return match (key) {
            case 0x01 => this.HEADER_TABLE_SIZE
            case 0x02 => this.ENABLE_PUSH
            case 0x03 => this.MAX_CONCURRENT_STREAMS
            case 0x04 => this.INITIAL_WINDOW_SIZE
            case 0x05 => this.MAX_FRAME_SIZE
            case 0x06 => this.MAX_HEADER_LIST_SIZE
            case _ => throw ProtocolErrorException()
        }
    } 
}

// PROTOCOL_ERROR
public class ProtocolErrorException <: Exception {
    public init(){
        super()
    }
    public init(string: String) {
        super("ProtocolErrorException: ${string}")
    }
}

// FLOW_CONTROL_ERROR
public class FlowControlErrorException <: Exception {
    public init(){
        super()
    }
    public init(string: String) {
        super("FlowControlErrorException: ${string}")
    }
}

// FRAME_SIZE_ERROR
public class FrameSizeErrorException <: Exception {
    public init(){
        super()
    }
    public init(string: String) {
        super("FrameSizeErrorException: ${string}")
    }
}

