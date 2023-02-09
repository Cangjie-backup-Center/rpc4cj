package internal.resolver.dns

from std import socket.*
from std import collection.*

let AI_IPPROTO_TCP: UInt8 = 6
let AI_IPPROTO_UDP: UInt8 = 17

foreign {
    func okhttp_SOCKET_GetAddrInfo(net: UInt8, damin: CString): CPointer<UInt8>

    @fastNative
    func free(ptr: CPointer<Unit>): Unit
}

public func resolveDomain(net: SocketNet, domain: String): ArrayList<(SocketAddressKind, Array<UInt8>)> {
    var protocol = match (net) {
        case TCP => AI_IPPROTO_TCP
        case UDP => AI_IPPROTO_UDP
    }
    var domainName = CString(domain)
    var ip = unsafe { okhttp_SOCKET_GetAddrInfo(protocol, domainName)}
    unsafe { domainName.free() }
    if (ip.isNull()) {
        throw Exception("parse domain = ${domain} fail ")
    }
    let size = Int64(unsafe { ip.read() })

    let arr = ArrayList<(SocketAddressKind, Array<UInt8>)>()
    var index = 1
    for (i in 0..size) {
        let sz = Int64(unsafe { ip.read(index) })
        index++
        if (sz != SOCK_ADDR_IPV4_LEN && sz != SOCK_ADDR_IPV6_LEN) {
            unsafe { free(CPointer<Unit>(ip)) }
            throw Exception("parse domain = ${domain} fail ")
        }
        var ips = Array<UInt8>(sz, item: 0)
        for (i in 0..sz) {
            ips[i] = unsafe { ip.read(i + index)}
        }
        index += sz
        match {
            case sz == SOCK_ADDR_IPV4_LEN => arr.append((IPv4, ips))
            case _ => arr.append((IPv6, ips))
        }
    }
    unsafe { free(CPointer<Unit>(ip)) }
    return arr
}
