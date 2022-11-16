package internal.resolver.dns

from std import convert.*

var DEFAULT_PORT = "443"

public func parseTarget(target: String, defaultPort!: String = DEFAULT_PORT): (String, UInt16) {
    var (host, port) = splitHostPort(target)
    if (host == "") {
        host = "localhost"
    }
    if (port == "") {
        port = defaultPort
    }
    //check ip
    var (ipv4,ipv4false) = parseIPv4(host)
    if (!ipv4false) {
        return (host, UInt16.parse(port))
    }
    var (ipv6,ipv6false) = parseIPv6(host)
    if (!ipv6false) {
        return (host, UInt16.parse(port))
    }
    //reslove
    var ipArr = match (resolveDomain(TCP, host, 0)) {
        case Some(route) => route[1]
        case None => throw Exception("could not find host ${host}")
    }
    var ip = ipArr[0].toString() + "." +
             ipArr[1].toString() + "." +
             ipArr[2].toString() + "." +
             ipArr[3].toString()
    return (ip, UInt16.parse(port))
}

func splitHostPort(target: String): (String, String) {
    if (target == "") {
        return ("","")
    }
    var address = target.split(':')
    if (address.size > 2) {
        throw Exception("illegal address")
    }
    if (address.size == 1) {
        return (address[0].toString(), "")
    }
    return (address[0].toString(), address[1])
}