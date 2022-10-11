
package util

from std import time.*
from std import io.*
from std import sync.*
from std import collection.*
from std import socket.*
from net import http.*
from encoding import base64.*
from std import format.*

from http2 import frame.*
from http2 import buffer.*
from http2 import hpack.*
from http2 import proto.*

import exceptions.*
import buffer.*

public let TIME_UTC_ZONE: Time = Time(1, Month.January, 1, loc: Location.UTC)

public let SettingHeaderTableSize      : UInt16 = 0x1
public let SettingEnablePush           : UInt16 = 0x2
public let SettingMaxConcurrentStreams : UInt16 = 0x3
public let settingInitialWindowSize    : UInt16 = 0x4
public let SettingMaxFrameSize         : UInt16 = 0x5
public let SettingMaxHeaderListSize    : UInt16 = 0x6


public var settingName: HashMap<UInt16, String> = HashMap<UInt16, String>([
    (SettingHeaderTableSize,      "HEADER_TABLE_SIZE"),
    (SettingEnablePush,           "ENABLE_PUSH"),
    (SettingMaxConcurrentStreams, "MAX_CONCURRENT_STREAMS"),
    (settingInitialWindowSize,    "INITIAL_WINDOW_SIZE"),
    (SettingMaxFrameSize,         "MAX_FRAME_SIZE"),
    (SettingMaxHeaderListSize,    "MAX_HEADER_LIST_SIZE")
])

//Nanoseconds elapsed since UTC on January 1, 1970(1970.01.01)
public func unixNano(): Int64 {
    let oldTime: Time = Time(1970, Month.January, 1, loc: Location.UTC)
    return Time.since(oldTime).nanoseconds()
}

public func validStreamID(streamID: UInt32): Bool {
    return streamID != 0 && (streamID & (1<<31)) == 0
}

public func validWireHeaderFieldName(v: String): Bool {
    if (v.isEmpty()) {
        return false
    }
    for (r in v) {
        if (!isTokenRune(Int64(UInt32(r)))) {
            return false
        }
        if ('A' <= r && r <= 'Z') {
            return false
        }
    }
    return true
}


public func handleContentSubtype(contentType: String): (String, Bool) {
    if (contentType.equals(baseContentType)) {
        return ("", true)
    }
    //The (k, v) of the transmitted header contains control characters after parsing
    if(contentType.contains(baseContentType)) {
        let res: String = clearHeadAndTailControlCharacters(contentType)
        if (res.equals(baseContentType)) {
            return ("", true)
        }
    }
    if (!contentType.startsWith(baseContentType)) {
        return ("", false)
    }
    // guaranteed since != baseContentType and has baseContentType prefix
    let char: Char = contentType[baseContentType.size]
    if (char == '+' || char == ';') {
        /*
         * For "application/grpc+" or "application/grpc;", This will return true
         * The previous validContentType function was tested as valid,
         * so we only said that no content subtype was specified in this case.
         */
        return (contentType[(baseContentType.size + 1) .. contentType.size], true)
    } else {
        return ("", false)
    }
}

public func clearHeadAndTailControlCharacters(contentType: String): String {
    if (!hasNotPrintable(contentType)) {
        return contentType
    }
    var arr: Array<UInt8> = contentType.toUtf8Array()
    var res: ArrayList<UInt8> = ArrayList<UInt8>()
    for(i in arr) {
        if(i >= 32 && i < 127) {
            res.append(i)
        }
    }
    if (arr.size == res.size) {
        return contentType
    }
    return String.fromUtf8(Array<UInt8>(res))
}

//If msg contains any characters not in 0x20-0x7E(32-126)/(' ' - '~'), return true
public func hasNotPrintable(msg: String): Bool {
    for (c in msg) {
        if (c < ' ' || c > '~') {
            return true
        }
    }
    return false
}

public func appendHashMapValue(map: HashMap<String, Array<String>>, name: String, value: String): Unit {
    let flag: Bool = map.contains(name)
    if (flag) {
        let arr: Array<String> = map.get(name) ?? Array<String>()
        var rst: Array<String> = Array<String>(arr.size + 1, item: "")
        for (i in 0..arr.size) {
            rst[i] = arr[i]
        }
        rst[arr.size] = value
        map.put(name, rst)
    } else {
        map.put(name, Array<String>([value]))
    }
}

public func headersEnded(frame: Frame): Bool {
    return (frame.getFlags() & FLAG_END_HEADERS) == FLAG_END_HEADERS
}

public func streamEnded(frame: Frame): Bool {
    return (frame.getFlags() & FLAG_END_STREAM) == FLAG_END_STREAM
}

public func hasPadded(frame: Frame): Bool {
    return (frame.getFlags() & FLAG_PADDED) == FLAG_PADDED
}

public func hasPriority(frame: Frame): Bool {
    return (frame.getFlags() & FLAG_PRIORITY) == FLAG_PRIORITY
}

public func isAck(frame: Frame): Bool {
    return (frame.getFlags() & FLAG_ACK) == FLAG_ACK
}

//Encapsulate the data stored in the payload in the data frame into Array<UInt8>and return it
public func getDataBuffer(frame: Frame): Array<UInt8> {
    var buffers: Array<ByteBuffer> = Array<ByteBuffer>()
    match(frame as Http2Frame) {
        case Some(v) => buffers = v.getData()
        case None => EMPTY_ARRAY_UINT8
    }
    if (buffers.size == 0) {
        return EMPTY_ARRAY_UINT8
    } else if (buffers.size == 1) {
        return Array<UInt8>(buffers[0])
    }
    var data: ArrayList<UInt8> = ArrayList<UInt8>(1024)
    for (buf in buffers) {
        data.appendAll(buf.getBuf())
    }
    return Array<UInt8>(data)
}





