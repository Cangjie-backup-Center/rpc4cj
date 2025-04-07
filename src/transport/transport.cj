/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * he file declars the abstract class ServerTransport.
 */
package rpc4cj.transport

/**
 * It is a common interface for all gRPC server side transport implementations.
 * Methods can be called concurrently from multiple goroutines,
 * but the Write method of a given stream will be called serially.
 * @author lipei
 * @since 0.32.5
 */
public abstract class ServerTransport <: Hashable & Equatable<ServerTransport> {

    protected let hashNum: Int64 = Random().nextInt64()

    /**
     * Receives the incoming stream using the given handler.
     *
     * @param handle of (Stream)->Unit
     * @param traceCtx of (String)->Unit
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    public func handleStreams(handle: (Stream) -> Unit, traceCtx: (String) -> Unit): Unit

    /**
     * Sends the header metadata of the given stream. WriteHeader cannot be called on all streams.
     *
     * @param s of Stream
     * @param md of HashMap<String,Array<String>>
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public func writeHeader(s: Stream, md: HashMap<String, Array<String>>): GrpcError

    /**
     * Sends data for a given stream. Write cannot be called on all streams.
     *
     * @param s of Stream
     * @param hdr of Array<UInt8>
     * @param data of Array<UInt8>
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public func write(s: Stream, hdr: Array<UInt8>, data: Array<UInt8>): GrpcError

    /**
     * Send the status of the stream to the client.
     * WriteStatus is the last call to the stream and always occurs.
     *
     * @param s of Stream
     * @param st of GrpcError
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public func writeStatus(s: Stream, st: GrpcError): GrpcError

    /**
     * The Function is close
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    public func close(): Unit

    /**
     * The Function is getRemoteAddr
     *
     * @return Type of SocketAddress
     * @since 0.32.5
     */
    public func getRemoteAddr(): SocketAddress

    /**
     * Notify the client that this ServerTransport stops accepting new RPCs.
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    public func drain(): Unit

    /**
     * Increase the number of messages sent through this transport.
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    public func incrMsgSent(): Unit

    /**
     * Increase the number of messages received through this transport.
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    public func incrMsgRecv(): Unit

    public func hashCode(): Int64 {
        return hashNum
    }

    public operator func ==(that: ServerTransport): Bool {
        return refEq(this, that)
    }

    public operator func !=(that: ServerTransport): Bool {
        return !refEq(this, that)
    }

    public func context(): Context
}




