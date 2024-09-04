/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package rpc4cj.internal

internal import std.socket.*
internal import std.collection.*

let AI_IPPROTO_TCP: UInt8 = 6
let AI_IPPROTO_UDP: UInt8 = 17

public func resolveDomain(net: SocketNet, domain: String): ArrayList<(AddressFamily, Array<UInt8>)> {
    var protocol = match (net) {
        case TCP => AI_IPPROTO_TCP
        case UDP => AI_IPPROTO_UDP
        case _ => throw Exception("parse net = ${net} fail ")
    }
    var domainName = unsafe { LibC.mallocCString(domain) }
    var ip = okhttp_SOCKET_GetAddrInfo(protocol, domainName)
    unsafe { LibC.free(domainName) }
    if (ip.isNull()) {
        throw Exception("parse domain = ${domain} fail ")
    }
    let size = Int64(unsafe { ip.read() })

    let arr = ArrayList<(AddressFamily, Array<UInt8>)>()
    var index = 1
    for (_ in 0..size) {
        let sz = Int64(unsafe { ip.read(index) })
        index++
        if (sz != SOCK_ADDR_IPV4_LEN && sz != SOCK_ADDR_IPV6_LEN) {
            unsafe { free(ip) }
            throw Exception("parse domain = ${domain} fail ")
        }
        let ips = Array<UInt8>(sz, item: 0)
        for (i in 0..sz) {
            ips[i] = unsafe { ip.read(i + index) }
        }
        index += sz
        match {
            case sz == SOCK_ADDR_IPV4_LEN => arr.append((AddressFamily.INET, ips))
            case sz == SOCK_ADDR_IPV6_LEN => arr.append((AddressFamily.INET6, ips))
            case _ => ()
        }
    }
    unsafe { free(ip) }
    return arr
}
