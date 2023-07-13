/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the util class.
 */

package http2.http

func isTT(b: UInt8): Bool {
    let ch = Char(UInt32(b))
    if (ch == ' ' || ch == '>') {
        return true
    }
    return false
}

func isWS(b: UInt8): Bool {
    return (b == b' ' || b == b'\n' || b == b'\r' || b == b'\t' || b == b'\u{0c}')
}

func DetectContentType(data: Array<UInt8>): String {
    DetectContentType1(data.slice(0, data.size))
}
func DetectContentType1(data: Array<UInt8>): String {
    let newData = if (data.size > SNIFF_LEN) {
        data[0..SNIFF_LEN]
    } else {
        data
    }
    var firstNonWS = 0
    for (i in 0..newData.size) {
        if (isWS(newData[i])) {
            firstNonWS = i
            break
        }
    }
    
    for (sig in sniffSignatures) {
        let ct = sig.matchSig(newData, firstNonWS)
        if (ct.size != 0) {
            return ct
        }
    }
    return "application/octet-stream"
}

let days: Array<String> = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
let months: Array<String> = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
func appendTime(sb: StringBuilder): Unit {
    let t = DateTime.now()
    let yy= t.year
    let mm = t.month
    let dd = t.dayOfMonth
    let hh = t.hour
    let mi = t.minute
    let ss = t.second
    let zone = t.zone
    // let (yy, mm, dd) = t.date()
    // let (hh, mi, ss) = t.clock()
    //let (zone, _) = t.zone()
    let day: String = days[t.dayOfWeek.value()]
    sb.append(day).append(", ")
        .append(dd).append(' ')
        .append(months[mm.value()]).append(' ')
        .append(yy).append(' ')
    if (hh < 10) {
        sb.append(0)
    }
    sb.append(hh).append(':')
    if (mi < 10) {
        sb.append(0)
    }
    sb.append(mi).append(':')
    if (ss < 10) {
        sb.append(0)
    }
    sb.append(ss).append(' ').append(zone)
}


public func appendTime(): String {
    let sb = StringBuilder()
    let t = DateTime.now()
    let yy= t.year
    let mm = t.month
    let dd = t.dayOfMonth
    let hh = t.hour
    let min = t.minute
    let ss = t.second
    let zone = t.zone
    let day: String = days[t.dayOfWeek.value()]
    sb.append(day).append(", ")
        .append(dd).append(' ')
        .append(months[mm.value()]).append(' ')
        .append(yy).append(' ')
    if (hh < 10) {
        sb.append(0)
    }
    sb.append(hh).append(':')
    if (min < 10) {
        sb.append(0)
    }
    sb.append(min).append(':')
    if (ss < 10) {
        sb.append(0)
    }
    sb.append(ss).append(' ').append(zone)
    return sb.toString()
}

public func appendTime(t: DateTime): String {
    let sb = StringBuilder()
    let yy= t.year
    let mm = t.month
    let dd = t.dayOfMonth
    let hh = t.hour
    let min = t.minute
    let ss = t.second
    let zone = t.zone
    let day: String = days[t.dayOfWeek.value()]
    sb.append(day).append(", ")
        .append(dd).append(' ')
        .append(months[mm.value()]).append(' ')
        .append(yy).append(' ')
    if (hh < 10) {
        sb.append(0)
    }
    sb.append(hh).append(':')
    if (min < 10) {
        sb.append(0)
    }
    sb.append(min).append(':')
    if (ss < 10) {
        sb.append(0)
    }
    sb.append(ss).append(' ').append(zone)
    return sb.toString()
}
