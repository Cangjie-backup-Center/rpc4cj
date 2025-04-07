/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package rpc4cj.util

public let EMPTY_HEADER_FIELD: HeaderField = HeaderField("", "")

let arrHexadecimal: Array<String> = [
    "0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
    "A", "B", "C", "D", "E", "F"
]
public func parseUInt8ToHexadecimal(num: UInt8): String {
    let remainder: UInt8 = num % 16
    let division: UInt8 = num / 16
    return "%" + arrHexadecimal[Int64(division)] + arrHexadecimal[Int64(remainder)]
}

/*
 * Used to encode the status code in the header field "grpc message".
 * It is percentage encoded and replaces invalid utf-8 characters with Unicode replacement characters.
 * It checks whether each byte in the msg is an allowed byte, and then encodes or passes it as a percentage.
 * When percentage encoding is performed, the bytes are converted to hexadecimal notation, preceded by "%".
 */
public func encodeGrpcMessage(msg: String): String {
    if (msg.isEmpty()) {
        return ""
    }
    for (c in msg.toRuneArray()) {
        if (!(c >= spaceByte && c <= tildeByte && c != percentByte)) {
            return encodeGrpcMessageUnchecked(msg)
        }
    }
    return msg
}

/*
 * Direct use within the scope of Asco code meter: "1a"=>"1a"
 * Conversion to% 16 base except ASK code table: "China"=>% E4% B8% AD% E5% 9B% BD
 */
public func encodeGrpcMessageUnchecked(str: String): String {
    var msg: String = str
    var buf: StringBuilder = StringBuilder()
    while (msg.size > 0) {
        let (num, size): (Int32, Int64) = decodeRuneInString(msg)
        let numArr: Array<UInt8> = Rune(num).toString().toArray()
        for (b in numArr) {
            if (size > 1) {
                buf.append(parseUInt8ToHexadecimal(b))
                continue
            }

            let bUInt32: UInt32 = UInt32(b)
            if (bUInt32 >= UInt32(spaceByte) && bUInt32 <= UInt32(tildeByte) && bUInt32 != UInt32(percentByte)) {
                buf.append(Rune(b))
            } else {
                buf.append(parseUInt8ToHexadecimal(b))
            }
        }
        msg = msg[size..msg.size]
    }
    return buf.toString()
}

/*
 * Join combines any number of MDs into one MD.
 * The value order of each key is determined by the rendering order of the mds containing these values.
 */
public func join(mds: HashMap<String, Array<String>>, md: HashMap<String, Array<String>>): Unit {
    for ((k, vv) in md) {
        if (mds.contains(k)) {
            var arr: Array<String> = Array<String>()
            match (mds.get(k)) {
                case Some(v) => arr = v
                case None => ()
            }
            let vals: Array<String> = Array<String>(arr.size + vv.size, item: "")
            vv.copyTo(vals, 0, 0, vv.size)
            arr.copyTo(vals, 0, vv.size, arr.size)
            mds.put(k, vals)
        } else {
            mds.put(k, vv)
        }
    }
    return
}


public func appendHeaderFieldsFromMD(headerFields: Array<HeaderField>, md: HashMap<String, Array<String>>): Array<HeaderField> {
    let buf: ArrayList<HeaderField> = ArrayList<HeaderField>(headerFields)
    for ((k, vv) in md) {
        if (isReservedHeader(k)) {
            //Clients are not allowed to read restriction headers after sending some unrestricted headers.
            continue
        }
        let num: Int64 = vv.size
        for (i in 0..num) {
            buf.append(HeaderField(k, encodeMetadataHeader(k, vv[i])))
        }
    }
    return Array<HeaderField>(buf)
}

public func encodeMetadataHeader(k: String, v: String): String {
    if (k.endsWith(binHdrSuffix)) {
        return encodeBinHeader(v.toArray())
    }
    return v
}

public func encodeBinHeader(arr: Array<UInt8>): String {
    return toBase64String(arr)
}


