/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the FrameFlag class.
 */

package rpc4cj.http2.frame

internal import rpc4cj.http2.exceptions.*


/**
 * The enum Error codes.
 * <p>
 * Error codes are 32-bit fields used in RST_STREAM and GOAWAY frames to indicate
 * the cause of a stream or connection error.  Error code shares a common code space.
 * Some error codes apply only to streams or entire connections and have no semantics
 * defined in other contexts.
 * <p>
 * The following error code is defined:
 * <p>
 * NO_ERROR (0x0):
 * The correlation condition is not the result of an error.  For example, GOAWAY might
 * contain this code to indicate that the connection is closed properly.
 * <p>
 * PROTOCOL_ERROR (0x1):
 * The endpoint detected a non-protocol specific error.  This error is used when more
 * specific error code is not available.
 * <p>
 * INTERNAL_ERROR (0x2):
 * The endpoint encountered an unexpected internal error.
 * <p>
 * FLOW_CONTROL_ERROR (0x3):
 * An endpoint detects that its peer has violated the flow control protocol.
 * <p>
 * SETTINGS_TIMEOUT (0x4):
 * The endpoint sends a SETTINGS frame but does not receive a response in time.
 * See section 6.5.3 (" Setting synchronization ").
 * <p>
 * STREAM_CLOSED (0x5):
 * An endpoint receives a frame after the stream is half-closed.  When the stream
 * is already half-closed and no longer receiving frame frames, it receives frame
 * frames.
 * <p>
 * FRAME_SIZE_ERROR (0x6):
 * The endpoint received an invalid frame size.
 * <p>
 * REFUSED_STREAM (0x7):
 * The endpoint rejects the flow before performing any application processing (see
 * Section 8.1.4, p. 541 for more information).
 * <p>
 * CANCEL (0x8):
 * An endpoint is used to indicate that the flow is no longer needed.
 * <p>
 * COMPRESSION_ERROR (0x9):
 * The endpoint cannot maintain the header compression context of the connection.
 * <p>
 * CONNECT_ERROR (0xa):
 * A connection established in response to a CONNECT request (Section 8.3, p. 462)
 * was reset or abnormally closed.
 * <p>
 * ENHANCE_YOUR_CALM (0xb):
 * An endpoint detects that its peer end is exhibiting behavior that may generate
 * excessive load.  Tell the other person to calm down.
 * <p>
 * INADEQUATE_SECURITY (0xc):
 * The underlying transport has properties that do not meet minimum security requirements
 * (see section 9.2).
 * <p>
 * HTTP_1_1_REQUIRED (0xd):
 * The endpoint requires HTTP/1.1 instead of HTTP/2.
 * <p>
 * Unknown or unsupported error code must not trigger any special behavior.  These
 * can be implemented as equivalent to INTERNAL_ERROR.
 */
public enum ErrorCodes <: ToString {
    | NO_ERROR
    | PROTOCOL_ERROR
    | INTERNAL_ERROR
    | FLOW_CONTROL_ERROR
    | SETTINGS_TIMEOUT
    | STREAM_CLOSED
    | FRAME_SIZE_ERROR
    | REFUSED_STREAM
    | CANCEL
    | COMPRESSION_ERROR
    | CONNECT_ERROR
    | ENHANCE_YOUR_CALM
    | INADEQUATE_SECURITY
    | HTTP_1_1_REQUIRED

    public func value(): Int64 {
        return match (this) {
            case NO_ERROR            => 0x00
            case PROTOCOL_ERROR      => 0x01
            case INTERNAL_ERROR      => 0x02
            case FLOW_CONTROL_ERROR  => 0x03
            case SETTINGS_TIMEOUT    => 0x04
            case STREAM_CLOSED       => 0x05
            case FRAME_SIZE_ERROR    => 0x06
            case REFUSED_STREAM      => 0x07
            case CANCEL              => 0x08
            case COMPRESSION_ERROR   => 0x09
            case CONNECT_ERROR       => 0x0a
            case ENHANCE_YOUR_CALM   => 0x0b
            case INADEQUATE_SECURITY => 0x0c
            case HTTP_1_1_REQUIRED   => 0x0d
        }
    }

    public func toString() : String {
        return this.value().toString()
    }
}
