/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

package rpc4cj.transport

public let FLAG_ACK: UInt8 = 0x1
public let FLAG_END_STREAM: UInt8 = 0x1
public let FLAG_END_HEADERS: UInt8 = 0x4
public let FLAG_PADDED: UInt8 = 0x8
public let FLAG_PRIORITY: UInt8 = 0x20

public let FREAM_DATA: UInt8 = 0x0
public let FREAM_HEADERS: UInt8 = 0x1
public let FREAM_PRIORITY: UInt8 = 0x2
public let FREAM_RST_STREAM: UInt8 = 0x3
public let FREAM_SETTINGS: UInt8 = 0x4
public let FREAM_PUSH_PROMISE: UInt8 = 0x5
public let FREAM_PING: UInt8 = 0x6
public let FREAM_GOAWAY: UInt8 = 0x7
public let FREAM_WINDOW_UPDATE: UInt8 = 0x8
public let FREAM_CONTINUATION: UInt8 = 0x9
public let FREAM_ALTSVC: UInt8 = 0xa
public let FREAM_ORIGIN: UInt8 = 0xc
public let FREAM_ERRORS: UInt8 = 0xd
public let FREAM_MAGIC: UInt8 = 0x80

let frameHeaderLen: Int64 = 9

public let ERROR_FRAME: Frame = Frame(0, FREAM_ERRORS, 0, 0)

let EMPTY_MHFRAME: MetaHeadersFrame = MetaHeadersFrame()

public let SettingHeaderTableSize      : Int64 = 0x1
public let SettingEnablePush           : Int64 = 0x2
public let SettingMaxConcurrentStreams : Int64 = 0x3
public let SettingInitialWindowSize    : Int64 = 0x4
public let SettingMaxFrameSize         : Int64 = 0x5
public let SettingMaxHeaderListSize    : Int64 = 0x6


public func hasPadded(flags: UInt8): Bool {
    return (flags & FLAG_PADDED) != 0
}

public func hasPriority(flags: UInt8): Bool {
    return (flags & FLAG_PRIORITY) != 0
}

public func isAck(flags: UInt8): Bool {
    return (flags & FLAG_ACK) != 0
}

public func headersEnded(flags: UInt8): Bool {
    return (flags & FLAG_END_HEADERS) != 0
}

public func streamEnded(flags: UInt8): Bool {
    return (flags & FLAG_END_STREAM) != 0
}


/*
 * Reports whether the header field is an http2 pseudo header. That is, it reports whether it starts with a colon.
 * However, there is no guarantee that it is a valid pseudo header field.
 */
public func isPseudo(hf: HeaderField): Bool {
    return hf.name.size != 0 && hf.name.startsWith(":")
}

func readFrameHeader(buf: Array<UInt8>): FrameHeader {
    return FrameHeader(
        length:   (UInt32(buf[0])<<16 | UInt32(buf[1])<<8 | UInt32(buf[2])),
        types:     buf[3],
        flags:    buf[4],
        streamID: (UInt32(buf[5])<<24 | UInt32(buf[6])<<16 | UInt32(buf[7])<<8 | UInt32(buf[8]))
    )
}

type FrameParser = (FrameHeader, (String) -> Unit, Array<UInt8>, Bool) -> (Frame, GrpcError)

let frameParsers = Array<FrameParser>([
    parseDataFrame,
    parseHeadersFrame,
    parsePriorityFrame,
    parseRSTStreamFrame,
    parseSettingsFrame,
    parsePushPromise,
    parsePingFrame,
    parseGoAwayFrame,
    parseWindowUpdateFrame,
    parseContinuationFrame
])

func typeFrameParser(t: UInt8): FrameParser {
    if (t >= 0 && t < 10) {
        return frameParsers[Int64(t)]
    }
    return parseUnknownFrame
}

func parseUnknownFrame(fh: FrameHeader, countError: (String) -> Unit,
                        payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    let frame: Frame = UnknownFrame(fh.length, fh.flags, fh.streamID, payload)
    if (hasCountError) {countError("countError")}
    return (frame, NULL_ERR)
}

func parseDataFrame(fh: FrameHeader, countError: (String) -> Unit,
                    payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (fh.streamID == 0) {
        if (hasCountError) {countError("frame_data_stream_0")}
        return (ERROR_FRAME, GrpcError(ErrCodeProtocol, "DATA frame with stream ID 0"))
    }

    var padLength: Int64 = 0
    var buf: Array<UInt8> = payload
    if (hasPadded(fh.flags)) {
        padLength = Int64(buf[0])
        let endIndex: Int64 = buf.size - padLength
        buf = buf[1 .. endIndex]
    }
    let frame: Frame = GrpcDataFrame(fh.length, fh.flags, fh.streamID, buf, padLength)
    return (frame, NULL_ERR)
}

func parseHeadersFrame(fh: FrameHeader, countError: (String) -> Unit,
                        payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {

    if (fh.streamID == 0) {
        if (hasCountError) {countError("frame_headers_zero_stream")}
        return (ERROR_FRAME, GrpcError(ErrCodeProtocol, "HEADERS frame with stream ID 0"))
    }
    var padLength: Int64 = 0
    var buf: Array<UInt8> = payload
    if (hasPadded(fh.flags)) {
        padLength = Int64(buf[0])
        let endIndex: Int64 = buf.size - padLength
        buf = buf[1 .. endIndex]
    }

    var myStreamDependency: Int64 = 0
    var myWeight: Int64 = 0
    var myExclusive: Bool = false
    let isPriority: Bool = hasPriority(fh.flags)
    if (isPriority) {
        let num: UInt32 = UInt32(buf[3]) | UInt32(buf[2])<<8 | UInt32(buf[1])<<16 | UInt32(buf[0])<<24
        myStreamDependency = Int64(num & 0x7fffffff)
        myExclusive = (Int64(num) != myStreamDependency)
        myWeight = Int64(buf[4])

        buf = buf[5 .. buf.size]
    }

    let frame: GrpcHeadersFrame = GrpcHeadersFrame(fh.length, fh.flags, fh.streamID, buf)
    if (isPriority) {
        frame.setPriority(myStreamDependency, myExclusive, myWeight)
    }
    return (frame, NULL_ERR)
}

func parsePriorityFrame(fh: FrameHeader, countError: (String) -> Unit,
                        payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (fh.streamID == 0) {
        if (hasCountError) {countError("frame_priority_zero_stream")}
        return (ERROR_FRAME, GrpcError(ErrCodeProtocol, "PRIORITY frame with stream ID 0"))
    }
    if (payload.size != 5) {
        if (hasCountError) {countError("frame_priority_bad_length")}
        return (ERROR_FRAME, GrpcError(ErrCodeFrameSize, "PRIORITY frame payload size was ${payload.size}; want 5"))
    }

    let num: UInt32 = UInt32(payload[3]) | UInt32(payload[2])<<8 | UInt32(payload[1])<<16 | UInt32(payload[0])<<24

    let myStreamDependency: Int64 = Int64(num & 0x7fffffff)
    let myWeight: Int64 = Int64(payload[4])
    let myExclusive: Bool = (Int64(num) != myStreamDependency)

    let hf: Frame = GrpcPriorityFrame(fh.length, fh.streamID, myStreamDependency, myExclusive, myWeight)
    return (hf, NULL_ERR)
}

func parseRSTStreamFrame(fh: FrameHeader, countError: (String) -> Unit,
                        payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (payload.size != 4) {
        if (hasCountError) {countError("frame_rststream_bad_len")}
        return (ERROR_FRAME, ConnectionError(ErrCodeFrameSize))
    }
    if (fh.streamID == 0) {
        if (hasCountError) {countError("frame_rststream_zero_stream")}
        return (ERROR_FRAME, ConnectionError(ErrCodeProtocol))
    }
    let errCode: UInt32 = UInt32(payload[3]) | UInt32(payload[2])<<8 | UInt32(payload[1])<<16 | UInt32(payload[0])<<24
    let frame: Frame = GrpcRSTStreamFrame(fh.length, fh.streamID, errCode)
    return (frame, NULL_ERR)
}

func parseSettingsFrame(fh: FrameHeader, countError: (String) -> Unit,
                        payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (isAck(fh.flags) && fh.length > 0) {
        if (hasCountError) {countError("frame_settings_ack_with_length")}
        return (ERROR_FRAME, ConnectionError(ErrCodeFrameSize))
    }
    if (fh.streamID != 0) {
        if (hasCountError) {countError("frame_settings_has_stream")}
        return (ERROR_FRAME, ConnectionError(ErrCodeProtocol))
    }
    if ((payload.size % 6) != 0) {
        if (hasCountError) {countError("frame_settings_mod_6")}
        return (ERROR_FRAME, ConnectionError(ErrCodeFrameSize))
    }
    let frame: GrpcSettingsFrame = GrpcSettingsFrame(fh.length, fh.flags, payload)
    let val: UInt32 = frame.getParameter(SettingInitialWindowSize - 1)
    if (val > (1<<31)-1) {
        if (hasCountError) {countError("frame_settings_window_size_too_big")}
        return (ERROR_FRAME, ConnectionError(ErrCodeFlowControl))
    }
    return (frame, NULL_ERR)
}

func parsePushPromise(fh: FrameHeader, countError: (String) -> Unit,
                    payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (fh.streamID == 0) {
        if (hasCountError) {countError("frame_pushpromise_zero_stream")}
        return (ERROR_FRAME, ConnectionError(ErrCodeProtocol))
    }
    var padLength: Int64 = 0
    var myPromiseID: Int64 = 0
    var buf: Array<UInt8> = payload
    if (hasPadded(fh.flags)) {
        padLength = Int64(buf[0])
        let num: UInt32 = UInt32(buf[4]) | UInt32(buf[3])<<8 | UInt32(buf[2])<<16 | UInt32(buf[1])<<24
        myPromiseID = Int64(num)
        let endIndex: Int64 = buf.size - padLength
        buf = buf[5 .. endIndex]
    } else {
        let num: UInt32 = UInt32(buf[3]) | UInt32(buf[2])<<8 | UInt32(buf[1])<<16 | UInt32(buf[0])<<24
        myPromiseID = Int64(num & (1<<31 - 1))
        buf = buf[4 .. buf.size]
    }

    let frame: Frame = GrpcPushPromiseFrame(fh.length, fh.flags, fh.streamID, buf, padLength, myPromiseID)
    return (frame, NULL_ERR)
}

func parsePingFrame(fh: FrameHeader, countError: (String) -> Unit,
                    payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (payload.size != 8) {
        if (hasCountError) {countError("frame_ping_length")}
        return (ERROR_FRAME, ConnectionError(ErrCodeFrameSize))
    }
    if (fh.streamID != 0) {
        if (hasCountError) {countError("frame_ping_has_stream")}
        return (ERROR_FRAME, ConnectionError(ErrCodeProtocol))
    }
    let frame: Frame = GrpcPingFrame(fh.length, fh.flags, payload.clone())
    return (frame, NULL_ERR)
}

func parseGoAwayFrame(fh: FrameHeader, countError: (String) -> Unit,
                    payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (fh.streamID != 0) {
        if (hasCountError) {countError("frame_goaway_has_stream")}
        return (ERROR_FRAME, ConnectionError(ErrCodeProtocol))
    }
    if (payload.size < 8) {
        if (hasCountError) {countError("frame_goaway_short")}
        return (ERROR_FRAME, ConnectionError(ErrCodeFrameSize))
    }
    let lastStreamID: UInt32 = UInt32(payload[3]) | UInt32(payload[2])<<8 | UInt32(payload[1])<<16 | UInt32(payload[0])<<24
    let errCode: UInt32 = UInt32(payload[7]) | UInt32(payload[6])<<8 | UInt32(payload[5])<<16 | UInt32(payload[4])<<24

    let data: Array<UInt8> = if (payload.size == 8) { EMPTY_ARRAY_UINT8 } else { payload[8..payload.size] }
    let frame: Frame = GrpcGoAwayFrame(fh.length, lastStreamID & (1<<31 - 1), errCode, data)
    return (frame, NULL_ERR)
}

func parseWindowUpdateFrame(fh: FrameHeader, countError: (String) -> Unit,
                            payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (payload.size != 4) {
        if (hasCountError) {countError("frame_windowupdate_bad_len")}
        return (ERROR_FRAME, ConnectionError(ErrCodeFrameSize))
    }
    let num: UInt32 = UInt32(payload[3]) | UInt32(payload[2])<<8 | UInt32(payload[1])<<16 | UInt32(payload[0])<<24
    let increment: UInt32 = num & 0x7fffffff // mask off high reserved bit
    if (increment == 0) {
        if (fh.streamID == 0) {
            if (hasCountError) {countError("frame_windowupdate_zero_inc_conn")}
            return (ERROR_FRAME, ConnectionError(ErrCodeProtocol))
        }
        if (hasCountError) {countError("frame_windowupdate_zero_inc_stream")}
        return (ERROR_FRAME, StreamError(streamID: fh.streamID, code: ErrCodeProtocol))
    }
    let frame: Frame = GrpcWindowUpdateFrame(fh.streamID, increment)
    return (frame, NULL_ERR)
}

func parseContinuationFrame(fh: FrameHeader, countError: (String) -> Unit,
                            payload: Array<UInt8>, hasCountError: Bool): (Frame, GrpcError) {
    if (fh.streamID == 0) {
        if (hasCountError) {countError("frame_continuation_zero_stream")}
        return (ERROR_FRAME, GrpcError(ErrCodeProtocol, "CONTINUATION frame with stream ID 0"))
    }
    let frame: Frame = GrpcContinuationFrame(fh.length, fh.flags, fh.streamID, payload)
    return (frame, NULL_ERR)
}
