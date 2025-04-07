/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

package rpc4cj.transport

/*
 * Defines the functions that run before creating a new stream on the server side.
 * If a non-zero error is returned, the stream is not created and the error is returned to the client.
 * If the error returned is a status error, the status code and message will be used, otherwise PermissionDenied will be a code and error.
 * Error() will be a message.
 * It is intended for situations where you do not want to waste resources to accept new flows (for example, rate limits).
 * For other general purposes, use interceptors.
 * Note that it is executed in each connected I/O goroutine, not in each RPC goroutine.
 * Therefore, the user should not have any blocking/time-consuming work in this handle.
 * Otherwise, all RPCs will slow down. Similarly, gRPC does not call this handle at the same time for the same reason.
 */
public class ServerInHandle {

    protected var f: (String) -> GrpcError
    protected var isNone: Bool = false

    public init() {
        this.isNone = true
        this.f = defaultServerInHandle
    }

    public init (f: (String) -> GrpcError) {
        this.f = f
    }

    public func isNull(): Bool {
        return this.isNone
    }
}