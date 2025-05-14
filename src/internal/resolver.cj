/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.internal

internal import std.convert.*

var DEFAULT_PORT = "443"

func parseTarget(target: String, defaultPort!: String = DEFAULT_PORT): (String, UInt16) {
    var (host, port) = splitHostPort(target)
    if (host == "") {
        host = "localhost"
    }
    if (port == "") {
        port = defaultPort
    }
    //check ip
    var (_,ipv4false) = parseIPv4(host)
    if (!ipv4false) {
        return (host, UInt16.parse(port))
    }
    //reslove
    var ipArr: ArrayList<IPAddress> = resolveDomain(host)
    var ip = ipArr[0].toString()
    return (ip, UInt16.parse(port))
}

func splitHostPort(target: String): (String, String) {
    if (target == "") {
        return ("","")
    }
    var address = target.split(":")
    if (address.size > 2) {
        throw Exception("illegal address")
    }
    if (address.size == 1) {
        return (address[0].toString(), "")
    }
    return (address[0].toString(), address[1])
}