/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */



package rpc4cj.http2.frame

public class FramesEncoder {

    public init(){}

    var callback: (RpcByteBuffer) -> Unit = {_ => return ()}
    
    public func encodeFrames(frames: Collection<Http2Frame>): Collection<RpcByteBuffer> {
       let bufs = LinkedListHttp2<RpcByteBuffer>()
       for (frame in frames) {
           bufs.appendAll(encodeFrame(frame))
       }
       return bufs
   }
    
    public func encodeFrame(frame: Http2Frame): Collection<RpcByteBuffer> {
       return match (frame.TYPE) {
           case 0x00 => encodeDataFrame        ((frame as DataFrame).getOrThrow())
           case 0x01 => encodeHeadersFrame     ((frame as HeadersFrame).getOrThrow())
           case 0x02 => encodePriorityFrame    ((frame as PriorityFrame).getOrThrow())
           case 0x03 => encodeResetFrame       ((frame as ResetFrame).getOrThrow())
           case 0x04 => encodeSettingsFrame    ((frame as SettingsFrame).getOrThrow())
           case 0x05 => encodePushPromiseFrame ((frame as PushPromiseFrame).getOrThrow())
           case 0x06 => encodePingFrame        ((frame as PingFrame).getOrThrow())
           case 0x07 => encodeGoAwayFrame      ((frame as GoAwayFrame).getOrThrow())
           case 0x08 => encodeWindowUpdateFrame((frame as WindowUpdateFrame).getOrThrow())
           case 0x09 => encodeContinuationFrame((frame as ContinuationFrame).getOrThrow())
           case _ => throw Exception("Not supported frame ${frame.TYPE}")
       }
   }

    public func encodeFrame(frame: Http2Frame, callBack: (RpcByteBuffer) -> Unit): Unit {
        this.callback = callBack
        return match (frame.TYPE) {
            case 0x00 => encodeDataFrameCallBack        ((frame as DataFrame).getOrThrow())
            case 0x01 => encodeHeadersFrameCallBack     ((frame as HeadersFrame).getOrThrow())
            case 0x02 => encodePriorityFrameCallBack    ((frame as PriorityFrame).getOrThrow())
            case 0x03 => encodeResetFrameCallBack       ((frame as ResetFrame).getOrThrow())
            case 0x04 => encodeSettingsFrameCallBack    ((frame as SettingsFrame).getOrThrow())
            case 0x05 => encodePushPromiseFrameCallBack ((frame as PushPromiseFrame).getOrThrow())
            case 0x06 => encodePingFrameCallBack        ((frame as PingFrame).getOrThrow())
            case 0x07 => encodeGoAwayFrameCallBack      ((frame as GoAwayFrame).getOrThrow())
            case 0x08 => encodeWindowUpdateFrameCallBack((frame as WindowUpdateFrame).getOrThrow())
            case 0x09 => encodeContinuationFrameCallBack((frame as ContinuationFrame).getOrThrow())
            case _ => throw Exception("Not supported frame ${frame.TYPE}")
        }
    }

    private func checkStreamid(flag: Bool, streamid: Int64): Unit {
        if (flag && streamid == 0) {
            throw FramesEncoderException()
        }
        if (!flag && streamid != 0) {
            throw FramesEncoderException()
        }
    }

    private func encodeDataFrame(frame: DataFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(true, frame.streamid)
        let buf = this.encodeDataFrameStart(frame)
        if (frame.getFlag(DataFrame.PADDED)) {
            return this.joinWithPadding(buf, frame.data, frame.padLength)
        } 
        return join(buf, frame.data)
    }

    private func encodeDataFrameCallBack(frame: DataFrame): Unit {
        this.checkStreamid(true, frame.streamid)
        let buf = this.encodeDataFrameStart(frame)
        if (frame.getFlag(DataFrame.PADDED)) {
            return this.joinWithPaddingCallBack(buf, frame.data, frame.padLength)
        } 
        return joinCallBack(buf, frame.data)
    }

    private func encodeHeadersFrame(frame: HeadersFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(true, frame.streamid)
        let buf = this.encodeHeadersFrameStart(frame)
        if (frame.getFlag(HeadersFrame.PADDED)) {
            return this.joinWithPadding(buf, frame.headerBlocks, frame.padLength)
        } 
        return join(buf, frame.headerBlocks)
    }

    private func encodeHeadersFrameCallBack(frame: HeadersFrame): Unit {
        this.checkStreamid(true, frame.streamid)
        let buf = this.encodeHeadersFrameStart(frame)
        if (frame.getFlag(HeadersFrame.PADDED)) {
            return this.joinWithPaddingCallBack(buf, frame.headerBlocks, frame.padLength)
        } 
        return joinCallBack(buf, frame.headerBlocks)
    }

    private func encodePriorityFrame(frame: PriorityFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(true, frame.streamid)
        let length = 5
        let buf = this.getBuffer(FRAME_HEADER_SIZE + length)
        this.putHeader(buf, length, frame.TYPE, NO_FLAGS, frame.streamid)
        this.putPriority(buf, frame.exclusive, frame.streamDependency, frame.weight)
        buf.flip()
        return [buf]
    }

    private func encodePriorityFrameCallBack(frame: PriorityFrame): Unit {
        this.checkStreamid(true, frame.streamid)
        let length = 5
        let buf = this.getBuffer(FRAME_HEADER_SIZE + length)
        this.putHeader(buf, length, frame.TYPE, NO_FLAGS, frame.streamid)
        this.putPriority(buf, frame.exclusive, frame.streamDependency, frame.weight)
        buf.flip()
        callback(buf)
    }

    private func encodeResetFrame(frame: ResetFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(true, frame.streamid)
        let length: Int64 = 4
        var buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + length)
        this.putHeader(buf, length, frame.TYPE, NO_FLAGS, frame.streamid)
        buf.putInt(Int32(frame.errorCode))
        buf.flip()
        return [buf]
    }

    private func encodeResetFrameCallBack(frame: ResetFrame): Unit {
        this.checkStreamid(true, frame.streamid)
        let length: Int64 = 4
        var buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + length)
        this.putHeader(buf, length, frame.TYPE, NO_FLAGS, frame.streamid)
        buf.putInt(Int32(frame.errorCode))
        buf.flip()
        callback(buf)
    }

    private func encodeSettingsFrame(frame: SettingsFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(false, frame.streamid)
        let length: Int64 = frame.length
        var buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + length)
        this.putSettingsFrame(buf, frame, length)
        buf.flip()
        return [buf]
    }

    private func encodeSettingsFrameCallBack(frame: SettingsFrame): Unit {
        this.checkStreamid(false, frame.streamid)
        let length: Int64 = frame.length
        var buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + length)
        this.putSettingsFrame(buf, frame, length)
        buf.flip()
        callback(buf)
    }

    private func encodePushPromiseFrame(frame: PushPromiseFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(true, frame.streamid)
        let isPadded = frame.getFlag(frame.PADDED)
        let length = if (isPadded) {
            frame.headerLength + 5
        } else {
            frame.headerLength + 4
        }
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + if (isPadded) {5} else {4})
        this.putHeader(buf, length, frame.TYPE, frame.flags, frame.streamid)
        if (isPadded) {
            buf.put(UInt8(frame.padLength))
        }
        buf.putInt(Int32(frame.promisedStream))
        buf.flip()
        if (frame.getFlag(frame.PADDED)) {
            return joinWithPadding(buf, frame.headerBlocks, frame.padLength)
        }
        return join(buf, frame.headerBlocks)
    }

    private func encodePushPromiseFrameCallBack(frame: PushPromiseFrame): Unit {
        this.checkStreamid(true, frame.streamid)
        let isPadded = frame.getFlag(frame.PADDED)
        let length = if (isPadded) {
            frame.headerLength + 5
        } else {
            frame.headerLength + 4
        }
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + if (isPadded) {5} else {4})
        this.putHeader(buf, length, frame.TYPE, frame.flags, frame.streamid)
        if (isPadded) {
            buf.put(UInt8(frame.padLength))
        }
        buf.putInt(Int32(frame.promisedStream))
        buf.flip()
        if (frame.getFlag(frame.PADDED)) {
            return joinWithPaddingCallBack(buf, frame.headerBlocks, frame.padLength)
        }
        return joinCallBack(buf, frame.headerBlocks)
    }

    private func encodePingFrame(frame: PingFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(false, frame.streamid)
        let buf = this.getBuffer(FRAME_HEADER_SIZE + frame.length)
        this.putHeader(buf, frame.length, frame.TYPE, frame.flags, ZERO_STREAM)
        buf.put(frame.data)
        buf.flip()
        return [buf]
    }

    private func encodePingFrameCallBack(frame: PingFrame): Unit {
        this.checkStreamid(false, frame.streamid)
        let buf = this.getBuffer(FRAME_HEADER_SIZE + frame.length)
        this.putHeader(buf, frame.length, frame.TYPE, frame.flags, ZERO_STREAM)
        buf.put(frame.data)
        buf.flip()
        callback(buf)
    }

    private func encodeGoAwayFrame(frame: GoAwayFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(false, frame.streamid)
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + frame.length)
        this.putHeader(buf, frame.length, frame.TYPE, NO_FLAGS, ZERO_STREAM)
        buf.putInt(Int32(frame.lastStream))
        buf.putInt(Int32(frame.errorCode))
        if (frame.debugData.size > 0) {
            buf.put(frame.debugData)
        }
        buf.flip()
        return [buf]
    }

    private func encodeGoAwayFrameCallBack(frame: GoAwayFrame): Unit {
        this.checkStreamid(false, frame.streamid)
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + frame.length)
        this.putHeader(buf, frame.length, frame.TYPE, NO_FLAGS, ZERO_STREAM)
        buf.putInt(Int32(frame.lastStream))
        buf.putInt(Int32(frame.errorCode))
        if (frame.debugData.size > 0) {
            buf.put(frame.debugData)
        }
        buf.flip()
        callback(buf)
    }

    private func encodeWindowUpdateFrame(frame: WindowUpdateFrame): Collection<RpcByteBuffer> {
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + frame.length)
        this.putHeader(buf, frame.length, frame.TYPE, NO_FLAGS, frame.streamid)
        buf.putInt(Int32(frame.update))
        buf.flip()
        return [buf]
    }

    private func encodeWindowUpdateFrameCallBack(frame: WindowUpdateFrame): Unit {
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + frame.length)
        this.putHeader(buf, frame.length, frame.TYPE, NO_FLAGS, frame.streamid)
        buf.putInt(Int32(frame.update))
        buf.flip()
        callback(buf)
    }

    private func encodeContinuationFrame(frame: ContinuationFrame): Collection<RpcByteBuffer> {
        this.checkStreamid(true, frame.streamid)
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE)
        let bufs = LinkedListHttp2<RpcByteBuffer>()
        this.putHeader(buf, frame.length, frame.TYPE, frame.flags, frame.streamid)
        buf.flip()
        bufs.append(buf)
        bufs.appendAll(frame.headerBlocks)
        return bufs
    }

    private func encodeContinuationFrameCallBack(frame: ContinuationFrame): Unit {
        this.checkStreamid(true, frame.streamid)
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE)
        this.putHeader(buf, frame.length, frame.TYPE, frame.flags, frame.streamid)
        buf.flip()
        callback(buf)
        for (block in frame.headerBlocks) {
            callback(block)
        }
    }

    private func putSettingsFrame(buf: RpcByteBuffer, frame: SettingsFrame, length: Int64): Unit {
        this.putHeader(buf, length, frame.TYPE, frame.flags, ZERO_STREAM)
        frame.toByteBuffer(buf)
    }

    private func encodeDataFrameStart(frame: DataFrame): RpcByteBuffer {
        let isPadded = frame.getFlag(DataFrame.PADDED)
        let length = frame.length
        let buf: RpcByteBuffer = this.getBuffer(FRAME_HEADER_SIZE + if (isPadded) { 1 } else { 0 })
        this.putHeader(buf, length, frame.TYPE, frame.flags, frame.streamid)
        if (isPadded) {
            buf.put(UInt8(frame.padLength))
        }
        buf.flip()
        return buf
    }

    private func encodeHeadersFrameStart(frame: HeadersFrame): RpcByteBuffer {
        let isPadded = frame.getFlag(HeadersFrame.PADDED)
        let hasPriority = frame.getFlag(HeadersFrame.PRIORITY)
        let length = frame.headerLength + match ((isPadded, hasPriority)) {
            case (true, true) => frame.padLength + 1 + 5
            case (false, true) => 5
            case (true, false) => frame.padLength + 1
            case _ => 0
        }
        let buf = this.getBuffer(FRAME_HEADER_SIZE + match ((isPadded, hasPriority)) {
            case (true, true) => 1 + 5
            case (false, true) => 5
            case (true, false) => 1
            case _ => 0
        })
        this.putHeader(buf, length, frame.TYPE, frame.flags, frame.streamid)
        if (isPadded) {
            buf.put(UInt8(frame.padLength))
        }
        if (hasPriority) {
            this.putPriority(buf, frame.exclusive, frame.streamDependency, frame.weight)
        }
        buf.flip()
        return buf
    }

    private func joinWithPadding(buf: RpcByteBuffer, data: Collection<RpcByteBuffer>, padLength: Int64): Collection<RpcByteBuffer> {
        if (data.size == 0) {
            return [buf, getPadding(padLength)]
        }
        if (data.size == 1) {
            return [buf, data.iterator().next().getOrThrow(), getPadding(padLength)]
        }
        if (data.size == 2) {
            let it = data.iterator()
            return [buf, it.next().getOrThrow(), it.next().getOrThrow(), getPadding(padLength)]
        }
        let list = LinkedListHttp2<RpcByteBuffer>()
        list.append(buf)
        list.appendAll(data)
        list.append(getPadding(padLength))
        return list
    }

    private func joinWithPaddingCallBack(buf: RpcByteBuffer, data: Collection<RpcByteBuffer>, padLength: Int64): Unit {
        if (data.size == 0) {
            // return [buf, getPadding(padLength)]
            callback(buf)
            callback(getPadding(padLength))
            return
        }
        if (data.size == 1) {
            callback(buf)
            callback(data.iterator().next().getOrThrow())
            callback(getPadding(padLength))
            return
            // return [buf, data.iterator().next().getOrThrow(), getPadding(padLength)]
        }
        if (data.size == 2) {
            let it = data.iterator()
            callback(buf)
            callback(it.next().getOrThrow())
            callback(it.next().getOrThrow())
            callback(getPadding(padLength))
            return
            // return [buf, it.next().getOrThrow(), it.next().getOrThrow(), getPadding(padLength)]
        }
        callback(buf)
        for (da in data) {
            callback(da)
        }
        callback(getPadding(padLength))
    }

    private func join(buf: RpcByteBuffer, data: Collection<RpcByteBuffer>): Collection<RpcByteBuffer> {
        if (data.size == 0) {
            return [buf]
        }
        if (data.size == 1) {
            return [buf, data.iterator().next().getOrThrow()]
        }
        if (data.size == 2) {
            let it = data.iterator()
            return [buf, it.next().getOrThrow(), it.next().getOrThrow()]
        }
        let list = LinkedListHttp2<RpcByteBuffer>()
        list.append(buf)
        list.appendAll(data)
        return list
    }

    private func joinCallBack(buf: RpcByteBuffer, data: Collection<RpcByteBuffer>): Unit {
        if (data.size == 0) {
            callback(buf)
            return
        }
        if (data.size == 1) {
            callback(buf)
            callback(data.iterator().next().getOrThrow())
            return
        }
        if (data.size == 2) {
            let it = data.iterator()
            callback(buf)
            callback(it.next().getOrThrow())
            callback(it.next().getOrThrow())
            return
        }
        callback(buf)
        for (da in data) {
            callback(da)
        }
    }

    @OverflowWrapping
    private func putHeader(buf: RpcByteBuffer, length: Int64, types: Int64, flags: Int64, streamId: Int64): Unit {
        let num: Int64 = (length << 8) + types
        buf.putInt(Int32(num))
        buf.put(UInt8(flags))
        buf.putInt(Int32(streamId))
    }

    private func putPriority(buf: RpcByteBuffer, exclusive: Bool, streamDependency: Int64, weight: Int64): Unit {
        let num: Int64 = if (exclusive) {
            streamDependency + (1 << 31)
        } else {
            streamDependency
        }
        buf.putInt(Int32(num))
        buf.put(UInt8(weight))
    }

    private func getBuffer(capacity: Int64): RpcByteBuffer {
        return RpcByteBuffer.allocate(capacity)
    }

    protected func getPadding(length: Int64): RpcByteBuffer {
        if (length > 255) {
            throw Exception("Padding too big!")
        }
        return RpcByteBuffer.allocate(length)
    }
}
