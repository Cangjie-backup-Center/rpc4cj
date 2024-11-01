/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

package rpc4cj.util


/*
 * The interface is AuthInfo
 * @author chenshushen
 * @since 0.31.4
 */
public interface AuthInfo {
    /*
     * The Function is authType
     *
     * @return Type of String
     */
    func authType(): String
}


public struct CommonAuthInfo {
    /* var member securityLevel type is SecurityLevel */
    public var securityLevel: SecurityLevel = InvalidSecurityLevel

    /*
     * The Function is getCommonAuthInfo
     *
     * @return Type of CommonAuthInfo
     */
    public func getCommonAuthInfo(): CommonAuthInfo {
        return this
    }
}

public enum SecurityLevel{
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
public class Info <: AuthInfo {
    /* var member commonAuthInfo type is CommonAuthInfo */
    var commonAuthInfo: CommonAuthInfo

    /*
     * The Function is init constructor
     *
     * @param commonAuthInfo of CommonAuthInfo
     */
    public init(commonAuthInfo: CommonAuthInfo) {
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
