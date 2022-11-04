package internal.resolver.dns

let SOCK_ADDR_IPV4_LEN: Int64 = 4
let SOCK_ADDR_IPV6_LEN: Int64 = 16

let BIG: Int64 = 0xFFFFFF

func parseIPv4(address: String): (Array<UInt8>, Bool) {
    var it = address.lazySplit('.')
    var ip = Array<UInt8>(SOCK_ADDR_IPV4_LEN, item: 0)
    for(i in 0..SOCK_ADDR_IPV4_LEN) {
        match (it.next()) {
            case Some(v) =>
                if (v.size == 0) {
                    return (Array<UInt8>(), true)
                }
                var n = stoi(v)
                if (n<0 || n>255) {
                    return (Array<UInt8>(), true)
                }
                ip[i] = UInt8(n)
            case None => return (Array<UInt8>(), true)
        }
    }
    match (it.next()) {
        case None => return (ip, false)
        case _ => return (Array<UInt8>(), true)
    }
}

func parseIPv6(str: String): (Array<UInt8>, Bool) {
    var s = str
    var ip = Array<UInt8>(SOCK_ADDR_IPV6_LEN, item: 0)
    var ellipsis = -1
    let pk = Array<UInt8>()
    if (s.size >= 2 && s.startsWith("::")) {
        ellipsis = 0
        s = s.trimLeft("::")
        if (s.size == 0) {
            return (ip, true)
        }
    }
    var i = 0
    while (i < SOCK_ADDR_IPV6_LEN) {
        let (n, c, ok) = xtoi(s)
        if (!ok || n > 0xFFFF) {
            return (pk, true)
        }
        if (c < s.size && s.charAt(c) == '.') {
            if (ellipsis < 0 && i != (SOCK_ADDR_IPV6_LEN - SOCK_ADDR_IPV4_LEN)) {
                return (pk, true)
            }
            if ((i + SOCK_ADDR_IPV4_LEN) > SOCK_ADDR_IPV6_LEN) {
                return (pk, true)
            }
            var (ip4, ip4b) = parseIPv4(s)
            if (ip4.isEmpty() || ip4b) {
                return (pk, true)
            }
            ip[i] = ip4[0]
            ip[i+1] = ip4[1]
            ip[i+2] = ip4[2]
            ip[i+3] = ip4[3]
            s = ""
            i += SOCK_ADDR_IPV4_LEN
            break
        }
        ip[i] = UInt8(n >> 8)
        ip[i+1] = UInt8(n)
        i += 2
        s = s.substring(c)
        if (s.size == 0) {
            break
        }
        if (s.charAt(0) != ':' || s.size == 1) {
            return (pk, true)
        }
        s = s.substring(1)
        if (s.charAt(0) == ':') {
            if (ellipsis >= 0) {
                return (pk, true)
            }
            ellipsis = i
            s.substring(1)
            if (s.size == 0) {
                break
            }
        }
    }
    if (s.size != 0) {
        return (pk, true)
    }
    if (i < SOCK_ADDR_IPV6_LEN) {
        if (ellipsis < 0) {
            return (pk, true) 
        }
        var n = SOCK_ADDR_IPV6_LEN -i
        for (j in (i-1)..=ellipsis:-1) {
            ip[j+n] = ip[j]
        }
        for (j in (ellipsis + n - 1)..=ellipsis:-1) {
            ip[j] = 0
        }
    } else if (ellipsis >= 0) {
        return (pk, true) 
    }
    return (ip, false) 
}

func xtoi(s: String): (Int64, Int64, Bool) {
    var n = 0
    var m = 0
    var i = 0
    for (c in s) {
        m = i + 1
        if ('0' <= c && c <= '9') {
            n *= 16
            n += Int64(UInt32(c)) - Int64(b'0')
        } else if ('a' <= c && c <= 'f') {
            n *= 16
            n += Int64(UInt32(c)) - Int64(b'a') + 10
        } else if ('A' <= c && c <= 'F') {
            n *= 16
            n += Int64(UInt32(c)) - Int64(b'A') + 10
        } else {
            m = i
            break
        }
        if (n >= BIG) {
            return (0, i, false)
        }
        i++
    }
    if (m == 0) {
        return (0, m, false)
    }
    return (n, m, true)
}

func stoi(s: String): Int64 {
    var num: Int64 = 0
    for (u in s.utf8View) {
        if (u < b'0' || u > b'9') {
            return -1
        }
        var n = u - b'0'
        num = num * 10 + Int64(n)
    }
    return num
}