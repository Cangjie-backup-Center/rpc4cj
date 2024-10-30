/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.net

internal import std.unicode.*
internal import rpc4cj.exceptions.*

public struct URL {
    public var Scheme: String = ""
    public var Opaque: String = ""    // encoded opaque data
    public var User: Userinfo =  Userinfo() // username and password information
    public var Host: String = ""    // host or host:port
    public var Path: String = ""    // path (relative paths may omit leading slash)
    public var RawPath: String = ""    // encoded path hint (see EscapedPath method)
    public var ForceQuery: Bool = false // append a query ('?') even if RawQuery is empty
    public var RawQuery: String = ""    // encoded query values, without '?'
    public var Fragment: String = ""    // fragment for references, without '#'
    public var RawFragment: String = ""    // encoded fragment hint (see EscapedFragment method)
}

/**
 * The Userinfo type is an immutable encapsulation of username and
 * password details for a URL. An existing Userinfo value is guaranteed
 * to have a username set (potentially empty, as allowed by RFC 2396),
 * and optionally a password.
 */
public struct Userinfo {
    var username: String = ""
}