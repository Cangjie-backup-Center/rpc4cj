/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package internal.resolver.dns

let SOCK_ADDR_IPV4_LEN: Int64 = 4
let SOCK_ADDR_IPV6_LEN: Int64 = 16

let BIG: Int64 = 0xFFFFFF

public let DEFAULT_ARRAY_UINT8: Array<UInt8> = Array<UInt8>()

func parseIPv4(address: String): (Array<UInt8>, Bool) {
    var it = address.lazySplit(".")
    var ip = Array<UInt8>(SOCK_ADDR_IPV4_LEN, item: 0)
    for(i in 0..SOCK_ADDR_IPV4_LEN) {
        match (it.next()) {
            case Some(v) =>
                if (v.size == 0) {
                    return (DEFAULT_ARRAY_UINT8, true)
                }
                var n = stoi(v)
                if (n<0 || n>255) {
                    return (DEFAULT_ARRAY_UINT8, true)
                }
                ip[i] = UInt8(n)
            case None => return (DEFAULT_ARRAY_UINT8, true)
        }
    }
    match (it.next()) {
        case None => return (ip, false)
        case _ => return (DEFAULT_ARRAY_UINT8, true)
    }
}

func stoi(s: String): Int64 {
    var num: Int64 = 0
    for (u in s.toArray()) {
        if (u < b'0' || u > b'9') {
            return -1
        }
        var n = u - b'0'
        num = num * 10 + Int64(n)
    }
    return num
}