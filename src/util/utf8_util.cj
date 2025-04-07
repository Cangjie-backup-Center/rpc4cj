/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package rpc4cj.util

//Error glyph or Unicode replacement character
let RuneError: Int32 = 65533

//The characters below RuneSelf are represented by a single byte.
let RuneSelf: Int32 = 0x80

//Maximum valid Unicode code point.
let MaxRune: Int32 = 1114111

//The maximum number of bytes of Unicode characters encoded by UTF-8.
let UTFMax: Int32 = 4

let maskx: UInt8 = 0b00111111 //63
let mask2: UInt8 = 0b00011111 //31
let mask3: UInt8 = 0b00001111 //15
let mask4: UInt8 = 0b00000111 //7


//The default minimum and maximum consecutive bytes. UInt8 value range (0~255)
let locb: UInt8 = 0b10000000 //128
let hicb: UInt8 = 0b10111111 //191

/*
 * The names of these constants are chosen for good alignment in the following table.
 * The first nibble is the index of the acceptor range or F in the special case of single byte.
 * The second half byte is the length or state of the symbol in the case of a special single byte.
 */
let xx: UInt8 = 0xF1  // invalid: size 1  //241
let as1: UInt8 = 0xF0 // ASCII: size 1    //240
let s1: UInt8 = 0x02  // accept 0, size 2 //2
let s2: UInt8 = 0x13  // accept 1, size 3 //19
let s3: UInt8 = 0x03  // accept 0, size 3 //3
let s4: UInt8 = 0x23  // accept 2, size 3 //35
let s5: UInt8 = 0x34  // accept 3, size 4 //52
let s6: UInt8 = 0x04  // accept 0, size 4 //4
let s7: UInt8 = 0x44  // accept 4, size 4 //68

//It is information about the first byte in the UTF-8 sequence.
var first: Array<UInt8> = [
    //   1   2   3   4   5   6   7   8   9   A   B   C   D   E   F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x00-0x0F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x10-0x1F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x20-0x2F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x30-0x3F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x40-0x4F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x50-0x5F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x60-0x6F
    as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, as1, // 0x70-0x7F
    //   1   2   3   4   5   6   7   8   9   A   B   C   D   E   F
    xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, // 0x80-0x8F
    xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, // 0x90-0x9F
    xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, // 0xA0-0xAF
    xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, // 0xB0-0xBF
    xx, xx, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, // 0xC0-0xCF
    s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, s1, // 0xD0-0xDF
    s2, s3, s3, s3, s3, s3, s3, s3, s3, s3, s3, s3, s3, s4, s3, s3, // 0xE0-0xEF
    s5, s6, s6, s6, s7, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx, xx  // 0xF0-0xFF
]

//The valid value range of the second byte in the UTF-8 sequence is given.
public class AcceptRange {
    //The lowest value of the second byte.
    protected var lo: UInt8
    //The maximum value of the second byte.
    protected var hi: UInt8

    init(lo: UInt8, hi: UInt8) {
        this.lo = lo
        this.hi = hi
    }
}

let EMPTY_AR: AcceptRange = AcceptRange(0, 0)

//The size of acceptRanges is 16 to avoid boundary checking in code that uses it.
var acceptRanges: Array<AcceptRange> = [
    AcceptRange(locb, hicb),
    AcceptRange(0xA0, hicb),
    AcceptRange(locb, 0x9F),
    AcceptRange(0x90, hicb),
    AcceptRange(locb, 0x8F),
    EMPTY_AR, EMPTY_AR, EMPTY_AR, EMPTY_AR, EMPTY_AR,
    EMPTY_AR, EMPTY_AR, EMPTY_AR, EMPTY_AR, EMPTY_AR,
    EMPTY_AR
]

/*
 * It is similar to DecodeRun, but its input is a string. If s is null, it returns (RuneError, 0).
 * Otherwise, if the encoding is invalid, it returns (RuneError, 1).
 * For the correct non empty UTF-8, both results are impossible.
 * If the encoded UTF-8 is incorrect, the encoded character is out of range,
 * or it is not the shortest UTF-8 encoding of the value, then the encoding is invalid.
 * No additional validation is performed.
 */
public func decodeRuneInString(str: String): (Int32, Int64) {
    let n: Int64 = str.size

    if (n < 1) {
        return (RuneError, 0)
    }
    let s0: Int32 = Int32(UInt32(str[0]))
    let x: UInt8 = first[Int64(s0)]
    if (x >= as1) {
        let mask: Int32 = (Int32(x) << 31) >> 31 // Create 0x0000 or 0xFFFF.
        let s0Int32: Int32 = s0
        return (s0Int32 ^ (s0Int32 & mask) | RuneError & mask, 1)
    }
    let sz: Int64 = Int64(x & 7)
    let accept: AcceptRange = acceptRanges[Int64(x >> 4)]
    if (n < sz) {
        return (RuneError, 1)
    }
    let s1: Int32 = Int32(UInt32(str[1]))
    if (s1 < Int32(accept.lo) || Int32(accept.hi) < s1) {
        return (RuneError, 1)
    }
    if (sz <= 2) {
        return ((s0 & Int32(mask2)) << 6 | s1 & Int32(maskx), 2)
    }
    let s2: Int32 = Int32(UInt32(str[2]))
    if (s2 < Int32(locb) || Int32(hicb) < s2) {
        return (RuneError, 1)
    }
    if (sz <= 3) {
        return ((s0 & Int32(mask3)) << 12 | (s1 & Int32(maskx)) << 6 | s2 & Int32(maskx), 3)
    }
    let s3: Int32 = Int32(UInt32(str[3]))
    if (s3 < Int32(locb) || Int32(hicb) < s3) {
        return (RuneError, 1)
    }
    return ((s0 & Int32(mask4)) << 18 | (s1 & Int32(maskx)) << 12 | (s2 & Int32(maskx)) << 6 | s3 & Int32(maskx), 4)
}

