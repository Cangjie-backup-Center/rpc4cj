/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the interface GrpcHandler, class RPCTagInfo, class ConnTagInfo.
 */
package rpc4cj.transport

/**
 * Define interfaces for related statistical processing (for example, RPC, connection).
 * @author lipei
 * @since 0.32.5
 */
public interface GrpcHandler {

    /*
     * Some information can be attached to a given context.
     * The context used for the remaining lifetime of the RPC will be derived from the returned context.
     */
    func tagRPC(info: RPCTagInfo): Unit

    /*
     * Process RPC statistics.
     *
     * @param stats of RPCStats
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    func handleRPC(stats: RPCStats): Unit

    /*
     * You can attach some information to a given context.
     * The returned context will be used for statistical processing.
     * For conn stats processing, the context used for this connection in HandleConn will be derived from the returned context.
     * For RPC state processing,
     * -On the server side, the context used for all RPCs on this connection in HandleRPC will be derived from the returned context.
     * -On the client side, the context is not derived from the returned context.
     *
     * @param ctInfo of ConnTagInfo
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    func tagConn(ctInfo: ConnTagInfo): Unit

    /*
     * Process Conn statistics.
     *
     * @param cs of ConnStats
     *
     * @return Type of Unit
     * @since 0.32.5
     */
    func handleConn(cs: ConnStats): Unit
}

/**
 * Defines the relevant information required by the RPC context marker.
 * @author lipei
 * @since 0.32.5
 */
public class RPCTagInfo {

    //an RPC method in the format of /package.service/method.
    public var fullMethodName: String = ""

    /*
     * Indicates whether this RPC is FailFat.
     * This field is only valid on the client side and is always false on the server side.
     */
    public var failFast: Bool = false

    /**
     * The Function is init constructor
     *
     * @param fullMethodName of String, and the Default value is ""
     * @param failFast of Bool, and the Default value is false
     * @since 0.32.5
     */
    public init (fullMethodName!: String = "", failFast!: Bool = false) {
        this.fullMethodName = fullMethodName
        this.failFast = failFast
    }

}

let DEFAULT_SADDRESS: SocketAddress = IPSocketAddress("0.0.0.0", 0)

/**
 * Define the relevant information required to connect the context marker.
 * @author lipei
 * @since 0.32.5
 */
public class ConnTagInfo {

    //Is the remote address of the corresponding connection.
    public var remoteAddr: SocketAddress

    //Is the remote address of the corresponding connection.
    public var localAddr: SocketAddress

    /**
     * The Function is init constructor
     *
     * @param remoteAddr of SocketAddress, and the Default value is DEFAULT_SADDRESS
     * @param localAddr of SocketAddress, and the Default value is DEFAULT_SADDRESS
     * @since 0.32.5
     */
    public init(remoteAddr!: SocketAddress = DEFAULT_SADDRESS, localAddr!: SocketAddress = DEFAULT_SADDRESS){
        this.remoteAddr = remoteAddr
        this.localAddr = localAddr
    }
}
