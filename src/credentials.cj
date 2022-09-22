/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the Info class.
 */
package grpc

/*
 * The interface is TransportCredentials
 * @author chenshushen
 * @since 0.31.4
 */
interface TransportCredentials {
    /*
     * The Function is clientHandshake
     *
     * @param s of String
     * @param socket of Socket
     *
     * @return Type of (Socket, AuthInfo)
     */
    func clientHandshake(s: String, socket: Socket): (Socket, AuthInfo)
    /*
     * The Function is serverHandshake
     *
     * @param socket of Socket
     *
     * @return Type of (Socket, AuthInfo)
     */
    func serverHandshake(socket: Socket): (Socket, AuthInfo)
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

/*
 * The interface is AuthInfo
 * @author chenshushen
 * @since 0.31.4
 */
interface AuthInfo {
    /*
     * The Function is authType
     *
     * @return Type of String
     */
    func authType(): String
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

struct ProtocolInfo {
    /* var member protocolVersion type is String */
    var protocolVersion: String = ""
    /* var member securityProtocol type is String */
    var securityProtocol: String = ""
    /* var member securityVersion type is String */
    var securityVersion: String = ""
    /* var member serverName type is String */
    var serverName: String = ""
}

struct CommonAuthInfo {
    /* var member securityLevel type is SecurityLevel */
    var securityLevel: SecurityLevel = InvalidSecurityLevel

    /*
     * The Function is getCommonAuthInfo
     *
     * @return Type of CommonAuthInfo
     */
    func getCommonAuthInfo(): CommonAuthInfo {
        return this
    }
}

enum SecurityLevel{
    | InvalidSecurityLevel
    | NoSecurity
    | IntegrityOnly
    | PrivacyAndIntegrity

    /**
     * The Function is toString
     *
     * @return Type of String
     */
    public func toString(): String {
        return match(this) {
            case InvalidSecurityLevel  => "InvalidSecurityLevel"
            case NoSecurity            => "NoSecurity"
            case IntegrityOnly         => "IntegrityOnly"
            case PrivacyAndIntegrity   => "PrivacyAndIntegrity"
        }
    }
}

/*
 * The class is Info inherited from AuthInfo
 * @author chenshushen
 * @since 0.31.4
 */
class Info <: AuthInfo {
    /* var member commonAuthInfo type is CommonAuthInfo */
    var commonAuthInfo: CommonAuthInfo

    /*
     * The Function is init constructor
     *
     * @param commonAuthInfo of CommonAuthInfo
     */
    init(commonAuthInfo: CommonAuthInfo) {
        this.commonAuthInfo = commonAuthInfo
    }

    /**
     * The Function is authType
     *
     * @return Type of String
     */
    public func authType(): String {
        return "insecure"
    }
}

struct InsecureTC <: TransportCredentials{
    /**
     * The Function is clientHandshake
     *
     * @param s of String
     * @param socket of Socket
     *
     * @return Type of (Socket, AuthInfo)
     */
    public func clientHandshake(s: String, socket: Socket): (Socket, AuthInfo) {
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
    public func serverHandshake(socket: Socket): (Socket, AuthInfo) {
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
    public func  overrideServerName(s: String):Unit {}
}