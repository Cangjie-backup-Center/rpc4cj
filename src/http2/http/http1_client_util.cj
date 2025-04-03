/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file The file declars the util function.
 */

package rpc4cj.http2.http

internal import stdx.encoding.hex.*
internal import std.time.*
internal import rpc4cj.http2.exceptions.*

/**
 * The Function is basicAuth
 *
 * @param username of String
 * @param password of String
 *
 * @return Type of String
 * @since 0.29.3
 */
public func basicAuth(username: String, password: String): String {
    let auth = username + ":" + password
    let arr = auth.toArray()
    return toHexString(arr)
}

/**
 * The Function is getRequestMethod
 *
 * @param m of String)
 *
 * @return Type of RequestMethod
 * @since 0.29.3
 */
public func getRequestMethod(m: String) : RequestMethod{
    return match {
        case m.contains("Get")     || m.contains("GET")     => RequestMethod.GET
        case m.contains("Head")    || m.contains("HEAD")    => RequestMethod.HEAD
        case m.contains("Post")    || m.contains("POST")    => RequestMethod.POST
        case m.contains("Put")     || m.contains("PUT")     => RequestMethod.PUT
        case m.contains("Delete")  || m.contains("DELETE")  => RequestMethod.DELETE
        case m.contains("Connect") || m.contains("CONNECT") => RequestMethod.CONNECT
        case m.contains("Options") || m.contains("OPTIONS") => RequestMethod.OPTIONS
        case m.contains("Patch")   || m.contains("PATCH")   => RequestMethod.PATCH
        case m.contains("Trace")   || m.contains("TRACE")   => RequestMethod.TRACE
        case _ => RequestMethod.GET
    }
}

public enum RequestMethod <: ToString {
    | GET
    | PUT
    | POST
    | HEAD
    | PATCH
    | TRACE
    | DELETE
    | CONNECT
    | OPTIONS

    public func toString(): String {
        return match(this) {
            case GET                => "GET"
            case PUT          => "PUT"
            case POST               => "POST"
            case HEAD   => "HEAD"
            case PATCH            => "PATCH"
            case TRACE       => "TRACE"
            case DELETE       => "DELETE"
            case CONNECT       => "CONNECT"
            case OPTIONS       => "OPTIONS"
        }
    }
}