/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the Info class.
 */
package rpc4cj.grpc

/*
 * The interface is TransportCredentials
 * @author chenshushen
 * @since 0.31.4
 */
public interface TransportCredentials {
    /*
     * The Function is clientHandshake
     *
     * @param s of String
     * @param socket of Socket
     *
     * @return Type of (Socket, AuthInfo)
     */
    func clientHandshake(s: String, socket: StreamingSocket): (StreamingSocket, AuthInfo)
    /*
     * The Function is serverHandshake
     *
     * @param socket of Socket
     *
     * @return Type of (Socket, AuthInfo)
     */
    func serverHandshake(socket: StreamingSocket): (StreamingSocket, AuthInfo)
    /*
     * The Function is info
     *
     * @return Type of ProtocolInfo
     */
    func info(): ProtocolInfo
    /*
     * The Function is clone
     *
     * @return Type of TransportCredentials
     */
    func clone(): TransportCredentials
    /*
     * The Function is overrideServerName
     *
     * @param s of String
     *
     * @return Type of Unit
     */
    func overrideServerName(s: String): Unit
}

/**
 * The interface is PerRPCCredentials
 * @author chenshushen
 * @since 0.31.4
 */
public interface PerRPCCredentials {
    func getRequestMetadata(uri: ArrayList<String>): (HashMap<String, String>)
    func requireTransportSecurity(): Bool
}

public struct ProtocolInfo {
    /* var member protocolVersion type is String */
    var protocolVersion: String = ""
    /* var member securityProtocol type is String */
    var securityProtocol: String = ""
    /* var member securityVersion type is String */
    var securityVersion: String = ""
    /* var member serverName type is String */
    var serverName: String = ""
}

public struct InsecureTC <: TransportCredentials{
    /**
     * The Function is clientHandshake
     *
     * @param s of String
     * @param socket of Socket
     *
     * @return Type of (Socket, AuthInfo)
     */
    public func clientHandshake(s: String, socket: StreamingSocket): (StreamingSocket, AuthInfo) {
        s
        var commonAuthInfo = CommonAuthInfo()
        commonAuthInfo.securityLevel = SecurityLevel.NoSecurity
        return (socket, Info(commonAuthInfo))
    }

    /**
     * The Function is serverHandshake
     *
     * @param socket of Socket
     *
     * @return Type of (Socket, AuthInfo)
     */
    public func serverHandshake(socket: StreamingSocket): (StreamingSocket, AuthInfo) {
        var commonAuthInfo = CommonAuthInfo()
        commonAuthInfo.securityLevel = SecurityLevel.NoSecurity
        return (socket, Info(commonAuthInfo))
    }

    /**
     * The Function is info
     *
     * @return Type of ProtocolInfo
     */
    public func info(): ProtocolInfo {
        var protoinfo = ProtocolInfo()
        protoinfo.securityProtocol = "insecure"
        return protoinfo
    }

    /**
     * The Function is
     *
     * @return Type of TransportCredentials
     */
    public func  clone(): TransportCredentials {
        return this
    }

    /**
     * The Function is
     *
     * @param s of String
     *
     * @return Type of Unit
     */
    public func  overrideServerName(s: String):Unit {s}
}