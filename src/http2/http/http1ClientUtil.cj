/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the util function.
 */

package http2.http

from encoding import hex.*
from std import time.*
import http2.exceptions.*

func send(req: Request, rt: H1RoundTripper): H1Response {
    let u = req.url.userInfo
    let s: Option<String> = req.header.get("Authorization")
    let str = s ?? ""

    if (u.username() != "" && str.isEmpty()) {
        req.header.set("Authorization", "Basic " + basicAuth(u.username(), u.password() ?? ""))
    }
    return match (rt as Transport) {
        case Some(v) => v.roundTrip(req)
        case None => rt.roundTrip(req)
    }
}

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
    let arr = auth.toUtf8Array()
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

func indexFunc(str: String): Int64 {
    return indexFunc(str, true)
}

func indexFunc(str: String, b: Bool) : Int64 {
    var i = 0
    for (c in str) {
        if (isNotToken(Int64(UInt32(c))) == b) {
            return i
        }
        i++
    }
    return -1
}

func isNotToken(n: Int64): Bool {
    return !checkToken(n)
}

func checkToken(n: Int64): Bool {
    let isTokenTable = [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, true, true, true, false, false, true, true, false, true, true, false, true, true, true, true, true, true, true, true, true, true, false, false, false, false, false, false, false, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, false, false, false, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, false, true, false, true]
    return n >= 0 && n < isTokenTable.size && isTokenTable[n]
}