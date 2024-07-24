/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the UnaryServerInfo class and StreamServerInfo class.
 */
package rpc4cj.grpc

/**
 * Contains various information about server-side unary RPC.
 * Interceptors can change all per rpc information.
 * @author lipei
 * @since 0.32.5
 */
public class UnaryServerInfo {

    //The server is the service implementation provided by the user. This is read-only.
    public var server: Any

    //Is the complete RPC method string, that is,/package.service/method.
    public var fullMethod: String = ""

    /**
     * The Function is init constructor
     *
     * @param server of Any
     * @param fullMethod of String, and the Default value is ""
     * @since 0.32.5
     */
    public init(server!: Any, fullMethod!: String = ""){
        this.server = server
        this.fullMethod = fullMethod
    }
}

/**
 * Contains various information about server-side streaming RPC.
 * Interceptors can change all per rpc information.
 * @author lipei
 * @since 0.32.5
 */
public class StreamServerInfo {

    public var fullMethod: String = ""
    public var isClientStream: Bool = false
    public var isServerStream: Bool = false

    /**
     * The Function is init constructor
     *
     * @param fullMethod of String, and the Default value is ""
     * @param isClientStream of Bool, and the Default value is false
     * @param isServerStream of Bool, and the Default value is false
     * @since 0.32.5
     */
    public init(fullMethod!: String = "",
                isClientStream!: Bool = false,
                isServerStream!: Bool = false){
        this.fullMethod = fullMethod
        this.isClientStream = isClientStream
        this.isServerStream = isServerStream
    }
}

