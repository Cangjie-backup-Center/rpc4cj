/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

package rpc4cj.http2.frame

internal import std.collection.*
internal import rpc4cj.http2.buffer.*

public class FramesDecoder {

    private var currentBuffer: ?RpcByteBuffer

    private let tailBuffers: LinkedListHttp2<RpcByteBuffer> = LinkedListHttp2<RpcByteBuffer>()
    private var tailSize: Int64
    private var frameHeaderParsed: Bool
    private var frameLength: Int64
    private var frameType: Int64
    private var frameFlags: Int64 
    private var frameStreamid: Int64
    private var closed: Bool = false
    private var maxFrameSize: Int64
    
    private let doProcessFrames: (Http2Frame) -> Unit
    
    private static let COPY_THRESHOLD: Int64 = 8192

    public init (doFrames: (Http2Frame) -> Unit) {
        this(16 << 10, doFrames)
    }

    public init (maxFrameSize: Int64, doFrames: (Http2Frame) -> Unit) {
        this.maxFrameSize = maxFrameSize
        this.currentBuffer = None
        this.tailSize = 0
        this.frameHeaderParsed = false
        this.frameLength = 0
        this.frameType = -1
        this.frameFlags = 0
        this.frameStreamid = 0
        this.closed = false
        this.doProcessFrames = doFrames
    }

    public func decode(byteBuffer: RpcByteBuffer): Unit {
        if (closed) {
            byteBuffer.position(byteBuffer.limit())
            return
        }
        let remaining = byteBuffer.remaining()
        if (remaining > 0) {
            match (this.currentBuffer) {
                case None => this.currentBuffer = byteBuffer
                case Some(v) => 
                    var b: RpcByteBuffer = v
                    if (!this.tailBuffers.isEmpty()) {
                        b = this.tailBuffers.getLast()
                    }
                    var limit = b.limit()
                    var freeSpace = b.capacity() - limit
                    if (remaining <= COPY_THRESHOLD && freeSpace >= remaining) {
                        let position = b.position()
                        b.position(limit)
                        b.limit(limit + byteBuffer.remaining())
                        b.put(byteBuffer)
                        b.position(position)
                        if (b != this.currentBuffer.getOrThrow()) {
                            this.tailSize += remaining
                        }
                    } else {
                        this.tailBuffers.append(byteBuffer)
                        this.tailSize += remaining
                    }
            }
        }
        while (true) {
            match(nextFrame()) {
                case Some(v) => this.doProcessFrames(v)
                case None => break
            }
        }
    }

    private func nextFrame(): ?Http2Frame {
        while (true) {
            match (this.currentBuffer) {
                case None => return None
                case Some(currentBuf) =>
                    var available = currentBuf.remaining() + this.tailSize
                    if (!this.frameHeaderParsed) {
                        if (available >= FRAME_HEADER_SIZE) {
                            parseFrameHeader()
                            if (frameLength > maxFrameSize) {
                                return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, "Frame type(${frameType}) length(${frameLength}) exceeds MAX_FRAME_SIZE(${maxFrameSize})")
                            }
                            frameHeaderParsed = true
                        } else {
                            return None
                        }
                    }
                    var isNotNull = false
                    available = match (this.currentBuffer) {
                        case Some(v) => 
                            isNotNull = true
                            v.remaining() + this.tailSize
                        case None => 0
                    }
                    if ((this.frameLength == 0) || (isNotNull && available >= this.frameLength)) {
                        let frame = parseFrameBody()
                        frameHeaderParsed = false
                        match (frame) {
                            case Some(v) => return v
                            case None => ()
                        }
                    } else {
                        return None
                    }
            }
        }
        return None
    }

    private func parseFrameBody(): ?Http2Frame {
        if (!this.frameHeaderParsed) {
            return None
        }
        return match (this.frameType) {
            case 0x0 => parseDataFrame        (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x1 => parseHeadersFrame     (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x2 => parsePriorityFrame    (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x3 => parseResetFrame       (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x4 => parseSettingsFrame    (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x5 => parsePushPromiseFrame (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x6 => parsePingFrame        (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x7 => parseGoAwayFrame      (this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x8 => parseWindowUpdateFrame(this.frameLength, this.frameStreamid, this.frameFlags)
            case 0x9 => parseContinuationFrame(this.frameLength, this.frameStreamid, this.frameFlags)
            case _ => skipBytes(this.frameLength)
                return MalformedFrame(1, "Unknown extended frame")
        }
    }

    private func parseDataFrame(framelength: Int64, streamid: Int64, flags: Int64): ?Http2Frame {
        var frameLength: Int64 = framelength
        if (streamid == 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "zero streamId for DataFrame")
        }
        var padLength: Int64 = 0
        if ((flags & DataFrame.PADDED) != 0) {
            padLength = Int64(this.getByte())
            if (padLength >= Int64(frameLength)) {
                return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "the length of the padding is the length of the frame payload or greater")
            }
            frameLength--
        }
        let df = DataFrame(streamid, flags, getBuffers(true, frameLength - padLength), padLength)
        this.skipBytes(padLength)
        return df
    }

    private func parseHeadersFrame(framelength: Int64, streamid: Int64, flags: Int64): ?Http2Frame {
        if (streamid == 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "zero streamId for HeadersFrame")
        }
        var frameLength: Int64 = framelength
        var padLength = 0
        if ((flags & HeadersFrame.PADDED) != 0) {
            padLength = Int64(getByte())
            frameLength--
        }
        let hasPriority = (flags & HeadersFrame.PRIORITY) != 0
        var exclusive = false
        var streamDependency = 0
        var weight = 0
        if (hasPriority) {
            let x = Int64(getInt())
            exclusive = (x & 0x80000000) != 0
            streamDependency = x & 0x7fffffff
            weight = Int64(getByte())
            frameLength -= 5
        }
        if(frameLength < padLength) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "Padding exceeds the size remaining for the header block")
        }
        let hf = HeadersFrame(streamid, flags, getBuffers(false, frameLength - padLength), padLength)
        skipBytes(padLength)
        if (hasPriority) {
            hf.setPriority(streamDependency, exclusive, weight)
        }
        return hf
    }

    private func parsePriorityFrame(frameLength: Int64, streamid: Int64, _: Int64): ?Http2Frame {
        if (streamid == 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "zero streamId for PriorityFrame")
        }
        if (frameLength != 5) {
            skipBytes(frameLength)
            return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, streamid,
                    "PriorityFrame length is ${frameLength}, expected 5")
        }
        let x = Int64(this.getInt())
        let weight = Int64(this.getByte())
        return PriorityFrame(streamid, x & 0x7fffffff, (x & 0x80000000) != 0, weight)
    }

    private func parseResetFrame(frameLength: Int64, streamid: Int64, _: Int64): ?Http2Frame {
        if (streamid == 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "zero streamId for ResetFrame")
        }
        if(frameLength != 4) {
            return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, "ResetFrame length is ${frameLength}, expected 4")
        }
        return ResetFrame(streamid, Int64(getInt()))
    }

    private func parseSettingsFrame(frameLength: Int64, streamid: Int64, flags: Int64): ?Http2Frame {
        if (streamid != 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "non-zero streamId for SettingsFrame")
        }
        if ((SettingsFrame.ACK & flags) != 0 && frameLength > 0) {
            return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, "ACK SettingsFrame is not empty")
        }
        if (frameLength % 6 != 0) {
            return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, "invalid SettingsFrame size: ${frameLength}")
        }
        let sf = SettingsFrame(flags)
        for (_ in 0..frameLength / 6) {
            let id = getShort()
            let val = getUInt()
            if (id > 0 && id <= SettingsFrame.MAX_PARAM) {
                sf[Int64(id)] = Int64(UInt32(val))
            }
        }
        return sf
    }
    private func parsePushPromiseFrame(framelength: Int64, streamid: Int64, flags: Int64): ?Http2Frame {
        var frameLength: Int64 = framelength
        if (streamid == 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "zero streamId for PushPromiseFrame")
        }
        var padLength: Int32 = 0
        if ((flags & 0x8) != 0) {
            padLength = getByte()
            frameLength--
        }
        var promisedStream = Int64(getInt()) & 0x7fffffff
        frameLength -= 4
        if(frameLength < Int64(padLength)) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "Padding exceeds the size remaining for the PushPromiseFrame")
        }
        let ppf = PushPromiseFrame(streamid, flags, promisedStream, getBuffers(false, frameLength - Int64(padLength)), Int64(padLength))
        skipBytes(Int64(padLength))
        return ppf
    }

    private func parsePingFrame(frameLength: Int64, streamid: Int64, flags: Int64): ?Http2Frame {
        if (streamid != 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "non-zero streamId for PingFrame")
        }
        if(frameLength != 8) {
            return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, "PingFrame length is ${frameLength}, expected 8")
        }
        return PingFrame(flags, getBytes(8))
    }

    private func parseGoAwayFrame(frameLength: Int64, streamid: Int64, _: Int64): ?Http2Frame {
        if (streamid != 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "non-zero streamId for GoAwayFrame")
        }
        if (frameLength < 8) {
            return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, "Invalid GoAway frame size")
        }
        let lastStream = getInt() & 0x7fffffff
        let errorCode = getInt()
        let debugData = getBytes(frameLength - 8)
        return GoAwayFrame(Int64(lastStream), Int64(errorCode), debugData)
    }

    private func parseWindowUpdateFrame(frameLength: Int64, streamid: Int64, _: Int64): ?Http2Frame {
        if(frameLength != 4) {
            return MalformedFrame(ErrorFrame.LET_FRAME_SIZE_ERROR, "WindowUpdateFrame length is ${frameLength}, expected 4")
        }
        return WindowUpdateFrame(streamid, Int64(getInt()) & 0x7fffffff)
    }

    private func parseContinuationFrame(frameLength: Int64, streamid: Int64, flags: Int64): ?Http2Frame {
        if (streamid == 0) {
            return MalformedFrame(ErrorFrame.LET_PROTOCOL_ERROR, "zero streamId for ContinuationFrame")
        }
        return ContinuationFrame(streamid, flags, getBuffers(false, frameLength))
    }

    private func skipBytes(bytecount: Int64) {
        var byteCount: Int64 = bytecount
        while (byteCount > 0) {
            var remaining = this.currentBuffer.getOrThrow().remaining()
            var extract = min(remaining, byteCount)
            this.currentBuffer.getOrThrow().position(this.currentBuffer.getOrThrow().position() + extract)
            byteCount -= remaining
            nextBuffer()
        }
    }

    private func getBytes(number: Int64): Array<UInt8> {
        var bytes: Array<UInt8> = Array<UInt8>(number, repeat: 0)
        var offset: Int64 = 0
        var num: Int64 = number
        while (num > 0) {
            let length: Int64 = min(num, this.currentBuffer.getOrThrow().remaining())
            this.currentBuffer.getOrThrow().get(bytes, offset, length)
            offset += length
            num -= length
            nextBuffer()
        }
        return bytes
    }

    private func getBuffers(isDataFrame: Bool, byteCount: Int64): Collection<RpcByteBuffer> {
        var res: LinkedListHttp2<RpcByteBuffer> = LinkedListHttp2<RpcByteBuffer>()
        var bytecount: Int64 = byteCount
        while (bytecount > 0) {
            let remaining: Int64 = this.currentBuffer.getOrThrow().remaining()
            let extract: Int64 = min(remaining, bytecount)
            var extractedBuf: RpcByteBuffer
            if (isDataFrame) {
                extractedBuf = sliceWithLimitedCapacity(extract)
            } else {
                extractedBuf = sliceWithLimitedCapacity(extract)
            }
            res.append(extractedBuf)
            bytecount -= extract
            nextBuffer()
        }
        return res
    }

    private func parseFrameHeader() {
        let x = getInt()
        this.frameLength = Int64((x >> 8) & 0x00ffffff)
        this.frameType = Int64(x & 0xff)
        this.frameFlags = Int64(getByte())
        this.frameStreamid = Int64(getInt() & 0x7fffffff)
    }

    public func getInt(): Int32 {
        if (this.currentBuffer.getOrThrow().remaining() >= 4) {
            let res = currentBuffer.getOrThrow().getInt()
            nextBuffer()
            return res
        }
        var val = getByte()
        val = (val << 8) + getByte()
        val = (val << 8) + getByte()
        val = (val << 8) + getByte()
        return val
    }

    func getUInt(): UInt32 {
        if (this.currentBuffer.getOrThrow().remaining() >= 4) {
            let res = currentBuffer.getOrThrow().getUInt32()
            nextBuffer()
            return res
        }
        var val = getUInt32()
        val = (val << 8) + getUInt32()
        val = (val << 8) + getUInt32()
        val = (val << 8) + getUInt32()
        return val
    }

    public func getShort(): Int32 {
        if (this.currentBuffer.getOrThrow().remaining() >= 2) {
            let res: Int32 = Int32(this.currentBuffer.getOrThrow().getShort()) & 0xffff
            nextBuffer()
            return res
        }
        var val = getByte()
        val = (val << 8) + getByte()
        return val
    }

    private func nextBuffer() {
        if (!this.currentBuffer.getOrThrow().hasRemaining()) {
            if (this.tailBuffers.size == 0) {
                this.currentBuffer = None
            } else {
                this.currentBuffer = this.tailBuffers.removeFirst()
                this.tailSize -= this.currentBuffer.getOrThrow().remaining()
            }
        }
    }

    @OverflowWrapping
    public func getByte(): Int32 {
        let res = currentBuffer.getOrThrow().get() & 0xff
        nextBuffer()
        return Int32(res)
    }

    @OverflowWrapping
    func getUInt32(): UInt32 {
        let res = currentBuffer.getOrThrow().get() & 0xff
        nextBuffer()
        return UInt32(res)
    }

    private func sliceWithLimitedCapacity(amount: Int64): RpcByteBuffer {
        match (this.currentBuffer) {
            case Some(buffer) => 
                let index: Int64 = buffer.position() + amount
                let limit: Int64 = buffer.limit()
                if (index != limit) {
                    buffer.limit(index)
                } else {
                    buffer.limit(buffer.capacity())
                }
                var newb: RpcByteBuffer = buffer.slice()
                buffer.position(index)
                buffer.limit(limit)
                newb.limit(amount)
                return newb
            case None => throw FramesDecoderException()
        }
    }
}
