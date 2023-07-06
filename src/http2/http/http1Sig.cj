/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the util function.
 */

package http2.http

func HasPrefix(s: Array<UInt8>, prefix: Array<UInt8>): Bool {
    if (s.size < prefix.size) {
        return false
    }
    for (i in 0..s.size where s[i] != prefix[i]) {
        return false
    }
    return true
}

abstract class sniffSig {
    public func matchSig(data: Array<UInt8>, firstNonWS: Int64): String
}

class htmlSig <: sniffSig {
    public var value: Array<UInt8>
    public init(value: String) { this.value =value.toUtf8Array() }
    public func matchSig(data: Array<UInt8>, firstNonWS: Int64): String {
        let newData = data[0..firstNonWS]
        if (newData.size < value.size + 1) {
            return ""
        }
        var i = 0
        for (b in value) {
            var db = newData[i]
            let ch = Char(UInt32(b))
            if ('A' <= ch && ch <= 'Z') {
                db = db & 0xDF
            }
            if (b != db) {
                return ""
            }
            i++
        }
        if (!isTT(newData[value.size])) {
            return ""
        }
        return "text/html; charset=utf-8"
    }
}

class maskedSig <: sniffSig {
    public var mask: Array<UInt8>
    public var pat: Array<UInt8>
    public var skipWS: Bool
    public var ct: String
    public init(
        mask!: Array<UInt8>,
        pat!: Array<UInt8>,
        ct!: String,
        skipWS!: Bool = false
    ) {
        this.mask = mask
        this.pat = pat
        this.skipWS = skipWS
        this.ct = ct
    }

    public func matchSig(data: Array<UInt8>, firstNonWS: Int64): String {
        let newData = if (skipWS) {
            data[0..firstNonWS]
        } else {
            data
        }
        if (pat.size != mask.size) {
            return ""
        }
        if (newData.size < pat.size) {
            return ""
        }
        var i = 0
        for (pb in 0..pat.size) {
            var maskedData = newData[i] & mask[i]
            i++
            if (maskedData != pat[pb]) {
                return ""
            }
        }
        return ct
    }
}

class exactSig <: sniffSig {
    public var sig: Array<UInt8>
    public var ct: String
    public init(sig: Array<UInt8>, ct: String) {
        this.sig = sig
        this.ct = ct
    }
    public func matchSig(data: Array<UInt8>, firstNonWS: Int64): String {
        if (HasPrefix(data, sig)) {
            return ct
        }
        return ""
    }
}

class mp4Sig <: sniffSig {
    public func matchSig(data: Array<UInt8>, firstNonWS: Int64): String {
        if (data.size < 12) {
            return ""
        }
        return ""
    }
}

class textSig <: sniffSig {
    public func matchSig(data: Array<UInt8>, firstNonWS: Int64): String {
        let newData =  Array<UInt8>(data.size - firstNonWS, {i => data[firstNonWS + i]})
        for (b in newData) {
            if (b<=0x08 || (b >= 0x0E && b<= 0x1A) || (b >= 0x1C && b <= 0x1F)) {
                return ""
            }
        }
        return "text/plain; charset=utf-8"
    }
}

var sniffSignatures: Array<sniffSig> = [
    htmlSig("<!DOCTYPE HTML"),
    htmlSig("<HTML"),
    htmlSig("<HEAD"),
    htmlSig("<SCRIPT"),
    htmlSig("<IFRAME"),
    htmlSig("<H1"),
    htmlSig("<DIV"),
    htmlSig("<FONT"),
    htmlSig("<TABLE"),
    htmlSig("<A"),
    htmlSig("<STYLE"),
    htmlSig("<TITLE"),
    htmlSig("<B"),
    htmlSig("<BODY"),
    htmlSig("<BR"),
    htmlSig("<P"),
    htmlSig("<!--"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "<?xml".toUtf8Array(), skipWS: true, ct: "text/xml; charset=utf-8"),
    exactSig("%PDF-".toUtf8Array(), "application/pdf"),
    exactSig("%!PS-Adobe-".toUtf8Array(), "application/postscript"),
    maskedSig(mask: "\u{FF}\u{FF}\u{00}\u{00}".toUtf8Array(), pat: "\u{FE}\u{FF}\u{00}\u{00}".toUtf8Array(), ct: "text/plain; charset=utf-16be"),
    maskedSig(mask: "\u{FF}\u{FF}\u{00}\u{00}".toUtf8Array(), pat: "\u{FF}\u{FE}\u{00}\u{00}".toUtf8Array(), ct: "text/plain; charset=utf-16le"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{00}".toUtf8Array(), pat: "\u{EF}\u{BB}\u{BF}\u{00}".toUtf8Array(), ct: "text/plain; charset=utf-8"),
    
    exactSig("\u{00}\u{00}\u{01}\u{00}".toUtf8Array(), "image/x-icon"),
    exactSig("\u{00}\u{00}\u{02}\u{00}".toUtf8Array(), "image/x-icon"),
    exactSig("BM".toUtf8Array(), "image/bmp"),
    exactSig("GIF87a".toUtf8Array(), "image/gif"),
    exactSig("GIF89a".toUtf8Array(), "image/gif"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}\u{00}\u{00}\u{00}\u{00}\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "RIFF\u{00}\u{00}\u{00}\u{00}WEBPVP".toUtf8Array(), ct: "image/webp"),
    exactSig("\u{89}PNG\u{0D}\u{0A}\u{1A}\u{0A}".toUtf8Array(), "image/gif"),
    exactSig("\u{FF}\u{D8}\u{FF}".toUtf8Array(), "image/jpeg"),

    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: ".snd".toUtf8Array(), ct: "audio/basic"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}\u{00}\u{00}\u{00}\u{00}\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "FORM\u{00}\u{00}\u{00}\u{00}AIFF".toUtf8Array(), ct: "audio/aiff"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "ID3".toUtf8Array(), ct: "audio/mpeg"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "OggS\u{00}".toUtf8Array(), ct: "application/ogg"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "MThd\u{00}\u{00}\u{00}\u{06}".toUtf8Array(), ct: "audio/midi"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}\u{00}\u{00}\u{00}\u{00}\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "RIFF\u{00}\u{00}\u{00}\u{00}AVI ".toUtf8Array(), ct: "video/avi"),
    maskedSig(mask: "\u{FF}\u{FF}\u{FF}\u{FF}\u{00}\u{00}\u{00}\u{00}\u{FF}\u{FF}\u{FF}\u{FF}".toUtf8Array(), pat: "RIFF\u{00}\u{00}\u{00}\u{00}WAVE".toUtf8Array(), ct: "audio/wave"),

    mp4Sig(),
    exactSig("\u{1A}\u{45}\u{DF}\u{A3}".toUtf8Array(), "video/webm"),
    maskedSig(
        pat: "\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}LP".toUtf8Array(),
        mask: "\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{00}\u{FF}\u{FF}".toUtf8Array(),
        ct: "application/vnd.ms-fontobject"
    ),
    exactSig("\u{00}\u{01}\u{00}\u{00}".toUtf8Array(), "font/ttf"),
    exactSig("OTTO".toUtf8Array(), "font/otf"),
    exactSig("ttcf".toUtf8Array(), "font/collection"),
    exactSig("wOFF".toUtf8Array(), "font/woff"),
    exactSig("wOF2".toUtf8Array(), "font/woff2"),

    exactSig("\u{1F}\u{8B}\u{08}".toUtf8Array(), "application/x-gzip"),
    exactSig("PK\u{03}\u{04}".toUtf8Array(), "application/zip"),

    exactSig("Rar!\u{1A}\u{07}\u{00}".toUtf8Array(), "application/x-rar-compressed"),
    exactSig("Rar!\u{1A}\u{07}\u{01}\u{00}".toUtf8Array(), "application/x-rar-compressed"),
    exactSig("\u{00}\u{61}\u{73}\u{6D}".toUtf8Array(), "application/wasm"),

    textSig()
]