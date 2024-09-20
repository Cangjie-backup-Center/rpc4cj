/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

package rpc4cj.transport

public func defaultStringToUnit(_: String): Unit {}

public class Framer {
    protected var writer: BufWriter
    protected var reader: InputStream

    //Used to save the byte data just read from conn
    protected var readSocket: ByteArrayStream = ByteArrayStream(4096)

    protected var lastFrame: Frame = ERROR_FRAME

    protected var errDetail: GrpcError = NULL_ERR

    protected var countError: (String) -> Unit = defaultStringToUnit

    //If the last frame is an unfinished HEADERS/CONTINUATION, the lastHeaderStream is non-zero.
    protected var lastHeaderStream: UInt32 = 0

    /*
     * The framer's write method is allowed to write frames that do not conform to the HTTP/2 specification.
     * This allows framers to be used to test other HTTP/2 implementations for compliance.
     * If false, the Write method will tend to return an error rather than follow.
     */
    public var allowIllegalWrites: Bool = false

    /*
     * Allows the framer's ReadFrame method to return frames or frame sequences that do not meet the requirements.
     * This is used for testing and allows framers to be used to test whether other HTTP/2 implementations conform to the specification.
     * It is incompatible with ReadMetaHeaders.
     */
    public var allowIllegalReads: Bool = false

    //If it is not nil, ReadFrame will merge the header and continue frame together and return MetaHeaderFrame.
    public var readMetaHeaders: Decoder = Decoder.newDecode()

    public var maxHeaderListSize: UInt32 = 16 * 1024
    protected let lengthByte: Int64 = 3

    public init(conn: GRPCConnSocket, writeSize: Int64, reader!: InputStream = ByteArrayStream(), lastHeaderStream!: UInt32 = 0) {
        var writeBufferSize: Int64 = writeSize
        if (writeBufferSize < 0) {
            writeBufferSize = 0
        }
        this.writer = BufWriter(writeBufferSize, conn)
        this.reader = reader
        this.lastHeaderStream = lastHeaderStream
    }

    public init(reader: InputStream, writer: BufWriter, lastHeaderStream!: UInt32 = 0) {
        this.reader = reader
        this.writer = writer
        this.lastHeaderStream = lastHeaderStream
    }

    /*
     * It will perform a write to the underlying writer.
     * The caller is responsible for calling other write methods at the same time.
     * [-1, 4194, -1, 0, -1 1048]
     */
    public func writeSettings(settings: HashMap<UInt16, UInt32>): (Array<UInt8>, GrpcError) {
        var buf: Array<UInt8> = Array<UInt8>(settings.size * 6 + frameHeaderLen, repeat: 0)
        this.startWrite(buf, FREAM_SETTINGS, 0, 0)
        var index: Int64 = frameHeaderLen
        for ((k, v) in settings) {
            putUInt16(buf, UInt16(k), index)
            index += 2
            putUInt32(buf, v, index)
            index += 4
        }
        let err: GrpcError = this.endWrite(buf, settings.size * 6)
        return (buf, err)
    }

    public func writeSettingsAck(): (Array<UInt8>, GrpcError) {
        var buf: Array<UInt8> = Array<UInt8>(frameHeaderLen, repeat: 0)
        this.startWrite(buf, FREAM_SETTINGS, FLAG_ACK, 0)
        let err: GrpcError = this.endWrite(buf, 0)
        this.writer.flush()
        return (buf, err)
    }

    public func writePing(ack: Bool, data: Array<UInt8>): (Array<UInt8>, GrpcError) {
        var flags: UInt8 = 0
        if (ack) {
            flags = FLAG_ACK
        }
        var buf: Array<UInt8> = Array<UInt8>(frameHeaderLen + 8, repeat: 0)
        this.startWrite(buf, FREAM_PING, flags, 0)
        putByteArray(buf, data, frameHeaderLen)
        let err: GrpcError = this.endWrite(buf, 8)
        if (ack) {
            this.writer.flush()
        }
        return (buf, err)
    }

    /*
     * Write to WINDOW_ UPDATE frame. The increment value must be between 1 and 2147483647, inclusive.
     * If the stream ID is zero, the window update is applied to the entire connection.
     */
    public func writeWindowUpdate(streamID: UInt32, incr: UInt32): (Array<UInt8>, GrpcError) {
        if ((incr < 1 || incr > 2147483647) && !this.allowIllegalWrites) {
            return (EMPTY_ARRAY_UINT8, GrpcError(GrpcUnknown, "illegal window increment value"))
        }
        var buf: Array<UInt8> = Array<UInt8>(frameHeaderLen + 4, repeat: 0)
        this.startWrite(buf, FREAM_WINDOW_UPDATE, 0, streamID)
        putUInt32(buf, incr, frameHeaderLen)
        let err: GrpcError = this.endWrite(buf, 4)
        return (buf, err)
    }

    public func writeHeaders(streamID: UInt32, chunk: Array<UInt8>, endStream: Bool,
                            endHeaders: Bool, padLength: Int64): (Array<UInt8>, GrpcError) {
        if (!validStreamID(streamID)) {
            return (EMPTY_ARRAY_UINT8, GrpcError(GrpcUnknown, "Illegal streamid."))
        }
        var length: Int64 = frameHeaderLen + chunk.size + padLength
        if (padLength > 0) {
            length++
        }
        var buf: Array<UInt8> = Array<UInt8>(length, repeat: 0)
        var flags: UInt8 = 0
        if (padLength != 0) {
            flags |= FLAG_PADDED
        }
        if (endStream) {
            flags |= FLAG_END_STREAM
        }
        if (endHeaders) {
            flags |= FLAG_END_HEADERS
        }
        this.startWrite(buf, FREAM_HEADERS, flags, streamID)
        var index: Int64 = frameHeaderLen
        if (padLength > 0) {
            buf[frameHeaderLen] = UInt8(padLength)
            index++
        }
        putByteArray(buf, chunk, index)
        if (padLength > 0) {
            let src: Array<Byte> = Array<Byte>(padLength, repeat: 0)
            putByteArray(buf, src, index + chunk.size)
        }
        let err: GrpcError = this.endWrite(buf, chunk.size + padLength)
        if (endStream) {
            this.writer.flush()
        }
        return (buf, err)
    }

    public func writeRSTStream(streamID: UInt32, code: UInt32): (Array<UInt8>, GrpcError) {
        if (!validStreamID(streamID) && !this.allowIllegalWrites) {
            return (EMPTY_ARRAY_UINT8, GrpcError(GrpcUnknown, "invalid stream ID"))
        }
        var buf: Array<UInt8> = Array<UInt8>(frameHeaderLen + 4, repeat: 0)
        this.startWrite(buf, FREAM_RST_STREAM, 0, streamID)
        putUInt32(buf, code, frameHeaderLen)
        let err: GrpcError = this.endWrite(buf, 4)
        this.writer.flush()
        return (buf, err)
    }

    public func writeContinuation(streamID: UInt32, endHeaders: Bool, headerBlockFragment: Array<UInt8>): (Array<UInt8>, GrpcError) {
        if (!validStreamID(streamID) && !this.allowIllegalWrites) {
            return (EMPTY_ARRAY_UINT8, GrpcError(GrpcUnknown, "invalid stream ID"))
        }
        var flags: UInt8 = 0
        if (endHeaders) {
            flags |= FLAG_END_HEADERS
        }
        var buf: Array<UInt8> = Array<UInt8>(frameHeaderLen + headerBlockFragment.size, repeat: 0)
        this.startWrite(buf, FREAM_CONTINUATION, flags, streamID)
        putByteArray(buf, headerBlockFragment, frameHeaderLen)
        let err: GrpcError = this.endWrite(buf, headerBlockFragment.size)
        return (buf, err)
    }

    public func writeGoAway(maxStreamID: UInt32, code: UInt32, debugData: Array<UInt8>): (Array<UInt8>, GrpcError) {
        var buf: Array<UInt8> = Array<UInt8>(frameHeaderLen + 8 + debugData.size, repeat: 0)
        this.startWrite(buf, FREAM_GOAWAY, 0, 0)
        var index: Int64 = frameHeaderLen
        putUInt32(buf, maxStreamID, index)
        index += 4
        putUInt32(buf, code, index)
        index += 4
        putByteArray(buf, debugData, index)
        let err: GrpcError = this.endWrite(buf, 8 + debugData.size)
        this.writer.flush()
        return (buf, err)
    }

    public func writeData(streamID: UInt32, endStream: Bool, data: Array<UInt8>): (Array<UInt8>, GrpcError) {
        return this.writeDataPadded(streamID, endStream, data, EMPTY_ARRAY_UINT8)
    }

    public func writeDataPadded(streamID: UInt32, endStream: Bool, data: Array<UInt8>, pad: Array<UInt8>): (Array<UInt8>, GrpcError) {
        if (!validStreamID(streamID) && !this.allowIllegalWrites) {
            return (EMPTY_ARRAY_UINT8, errStreamID)
        }
        if (pad.size > 0) {
            if (pad.size > 255) {
                return (EMPTY_ARRAY_UINT8, errPadLength)
            }
            if (!this.allowIllegalWrites) {
                let num: Int64 = pad.size
                for (i in 0..num) {
                    if (pad[i] != 0) {
                        return (EMPTY_ARRAY_UINT8, errPadBytes)
                    }
                }
            }
        }
        var flags: UInt8 = 0
        if (endStream) {
            flags |= FLAG_END_STREAM
        }
        if (pad.size > 0) {
            flags |= FLAG_PADDED
        }
        var length: Int64 = frameHeaderLen + data.size + pad.size
        if (pad.size > 0) {
            length++
        }
        var buf: Array<UInt8> = Array<UInt8>(length, repeat: 0)
        this.startWrite(buf, FREAM_DATA, flags, streamID)
        var index: Int64 = frameHeaderLen
        if (pad.size > 0) {
            buf[frameHeaderLen] = UInt8(pad.size)
            index++
        }
        putByteArray(buf, data, index)
        index += data.size
        if (pad.size > 0) {
            putByteArray(buf, pad, index)
            index += pad.size
        }
        let err: GrpcError = this.endWrite(buf, index - frameHeaderLen)
        if (endStream) {
            this.writer.flush()
        }
        return (buf, err)
    }

    //Generate at least one frame or read all the time
    func readAllToFrame(len: Int64): Unit {
        let buf: Array<UInt8> = Array<UInt8>(1024, repeat: 0)
        while(true) {
            let (num, err): (Int64, GrpcError) = this.writer.read(buf)
            if(num <= 0 || !err.isNull()) { break }
            this.readSocket.write(buf[0..num])
            if (this.readSocket.remainLength >= len) { break }
        }
    }

    /*
     * Read a single frame. The returned frame is only valid until the next call to ReadFrame.
     * If the frame is larger than the value previously set with SetMaxReadFrameSize, the error returned is ErrFrameTooLarge.
     * Other errors may be ConnectionError, StreamError type, or any other error from the underlying reader.
     */
    public func readFrame(): (Frame, Bool, GrpcError) {
        let isMHFrame: Bool = false

        let headerBuf: Array<UInt8> = Array<UInt8>(9, repeat: 0)

        if (this.readSocket.remainLength == 0) {
            this.readSocket.clear()
        }
        if (this.readSocket.remainLength < 9) {
            readAllToFrame(9)
        }
        let num: Int64 = this.readSocket.read(headerBuf)

        let fh: FrameHeader = readFrameHeader(headerBuf)
        if(fh.types == FREAM_ERRORS || num < 9) {
            return (ERROR_FRAME, false, GrpcError(GrpcUnknown, "can not read from socket!"))
        }

        let length: Int64 = Int64(fh.length)
        let payload: Array<UInt8> = Array<UInt8>(length, repeat: 0)

        if (length > 0) {
            if (this.readSocket.remainLength < length) {
                readAllToFrame(length)
            }
            let numData: Int64 = this.readSocket.read(payload)

            if(numData < length) {
                return (ERROR_FRAME, false, GrpcError(GrpcUnknown, "read from socket letter than length, numData[${numData}] < length[${length}]!"))
            }
        }

        let (frame, err): (Frame, GrpcError) = typeFrameParser(fh.types)(fh, this.countError, payload, false)

        if (!err.isNull()) {
            return (frame, false, err)
        }

        if (frame.types == FREAM_HEADERS) {
            return this.readMetaFrame((frame as GrpcHeadersFrame).getOrThrow())
        }
        return (frame, isMHFrame, NULL_ERR)
    }

    /*
     * If f is the next invalid frame returned from ReadFrame, checkFrameOrder reports an error.
     * It mainly checks whether the header frame and continuous frame are continuous.
     */
    public func checkFrameOrder(frame: Frame): GrpcError {
        this.lastFrame = frame
        if (this.allowIllegalReads) {
            return NULL_ERR
        }

        if (this.lastHeaderStream != 0) {
            if (frame.types != FREAM_CONTINUATION) {
                return GrpcError(GrpcUnknown, "The current frame is not the end frame of the head, and the frame type is not CONTINUATION.")
            }
            if (frame.streamID != this.lastHeaderStream) {
                return GrpcError(GrpcUnknown, "got CONTINUATION for stream ${frame.streamID}; expected stream ${this.lastHeaderStream}.")
            }
        } else if (frame.types == FREAM_CONTINUATION) {
            return GrpcError(GrpcUnknown, "unexpected CONTINUATION for stream ${frame.streamID}")
        }

        if (frame.types == FREAM_HEADERS || frame.types == FREAM_DATA) {
            if (headersEnded(frame.flags)) {
                this.lastHeaderStream = 0
            } else {
                this.lastHeaderStream = frame.streamID
            }
        }
        return NULL_ERR
    }
    
    /*
     * Return 0 or more consecutive frames from fr, merge them into the provided hf,
     * and return MetaHeaderFrame with decoded hpack value.
     */
    public func readMetaFrame(hf: GrpcHeadersFrame): (MetaHeadersFrame, Bool, GrpcError) {
        let isMHFrame: Bool = true
        if (this.allowIllegalReads) {
            return (EMPTY_MHFRAME, isMHFrame, GrpcError(GrpcUnknown, "illegal use of allowIllegalReads with ReadMetaHeaders."))
        }

        let mh: MetaHeadersFrame = MetaHeadersFrame(headersFrame: hf)
        let _: Int64 = Int64(this.maxHeaderListSize)

        let hdec: Decoder = this.readMetaHeaders

        /*
         * Here, it is modified as: take out all payload data of 1 header frame+n continuation frames,
         * and encapsulate them into the headerPayloads.
         * Decompression is performed uniformly.
         */
        let payloads: ByteArrayStream = ByteArrayStream(1024)
        var hc: Frame = hf
        while(true) {
            if (hc.types == FREAM_HEADERS) {
                payloads.write((hc as GrpcHeadersFrame).getOrThrow().payload)
            } else if (hc.types == FREAM_CONTINUATION) {
                payloads.write((hc as GrpcContinuationFrame).getOrThrow().payload)
            }
            if (headersEnded(hc.flags)) {
                break
            }
            let (frame, _, err): (Frame, Bool, GrpcError) = readFrame()
            if (!err.isNull()) {
                return (EMPTY_MHFRAME, isMHFrame, err)
            } else {
                hc = frame
            }
        }
        let headerPayloads: Array<Byte> = payloads.readToEnd()
        let arrHeaderFields: Array<HeaderField> = hdec.decode(headerPayloads)

        mh.fields = arrHeaderFields
        let err: GrpcError = mh.checkPseudos()
        if (!err.isNull()) {
            this.errDetail = err
            return (EMPTY_MHFRAME, isMHFrame, StreamError(streamID: hf.streamID, code: ErrCodeProtocol, cause: err))
        }
        return (mh, isMHFrame, NULL_ERR)
    }

    func startWrite(buf: Array<UInt8>, ftype: UInt8, flags: UInt8, streamID: UInt32): Unit {
        buf[this.lengthByte] = ftype
        buf[this.lengthByte + 1] = flags
        buf[this.lengthByte + 2] = UInt8((streamID >> 24) & 0xFF)
        buf[this.lengthByte + 3] = UInt8((streamID >> 16) & 0xFF)
        buf[this.lengthByte + 4] = UInt8((streamID >> 8) & 0xFF)
        buf[this.lengthByte + 5] = UInt8(streamID & 0xFF)
    }

    func endWrite(buf: Array<UInt8>, length: Int64): GrpcError {
        if (length >= (1 << 24)) {
            return ErrFrameTooLarge
        }
        putByte3(buf, UInt32(length), 0)
        let (n, err): (Int64, GrpcError) = this.writer.write(buf)
        if (err.isNull() && n != (length + frameHeaderLen)) {
            return ErrShortWrite
        }
        return err
    }

}

