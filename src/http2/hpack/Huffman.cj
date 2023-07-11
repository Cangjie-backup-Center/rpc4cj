/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the ByteBuffer class.
 */

package http2.hpack

let HUFF_ACCEPTED: UInt16 = 0b100_0000_0000_0000
let HUFF_SYM: UInt16 = 0b1000_0000_0000_0000

/**
 * Huff encode count func.
 *
 * @return the Int64
 */
public func huff_encode_count(src: Array<UInt8>): Int64 {
    var nbits: Int64 = 0
    for (i in 0..src.size) {
        nbits += Int64(HUFF_SYM_TABLE[Int64(src[i])][0])
    }
    return (nbits + HpkConf.VAILD_BIT) / HpkConf.BYTE_SIZE
}

/**
 * Huff encode func.
 *
 * @return the func
 */
@overflowWrapping
public func huff_encode(bufs: ArrayList<UInt8>, src: Array<UInt8>) {
    var code: UInt64 = 0
    var nbits: Int64 = 0
    var index = bufs.size
    var avail: Int64 = bufs.capacity() - index
    for (i in 0..src.size) {
        let sym = HUFF_SYM_TABLE[Int64(src[i])]
        code |= UInt64(UInt64(sym[1]) << (32 - nbits))
        nbits += Int64(sym[0])
        if (nbits < 32) {
            continue
        }
        if (avail >= 4) {
            let temp = code >> 32
            bufs.append(UInt8((temp >> 24) & 0xff))
            bufs.append(UInt8((temp >> 16) & 0xff))
            bufs.append(UInt8((temp >> 8) & 0xff))
            bufs.append(UInt8(temp & 0xff))
            index += 4
            avail -= 4
            code <<= UInt64(32)
            nbits -= 32
            continue
        }

        while (nbits >= 8) {
            bufs.append(UInt8(code >> 56))
            index += 1
            code <<= UInt64(8)
            nbits -= 8
        }
        avail = bufs.capacity() - index
    }
    while (nbits >= 8) {
        bufs.append(UInt8(code >> 56))
        index += 1
        code <<= UInt64(8)
        nbits -= 8
    }
    if (nbits != 0) {
        bufs.append(UInt8(code >> 56) | UInt8(((1 << (8 - nbits)) - 1)))
        index += 1
    }
}

let MAYBE_EOS: UInt8 = 1
let DECODED: UInt8 = 2
let ERROR: UInt8 = 4

public func huff_decode (src: Array<Byte>, buf: Array<Byte>): (Int64, ?String){
    var decoder = HuffDecoder()
    var index = 0
    for (b in 0..src.size) {
        match (decoder.decode(src[b] >> 4)){
            case Some(v) => 
                buf[index] = v
                index ++ 
            case None => ()
        }
        match (decoder.decode(src[b] & 0xf)){
            case Some(v) => 
                buf[index] = v
                index ++ 
            case None => ()
        }
    }
    if (!decoder.isFinal()) {
        return (0, "InvalidHuffmanCode")
    }
    return (index, None)
}

struct HuffDecoder {
    var state: Int64 = 0
    var maybe_eos: Bool = false

    mut func decode (src: UInt8): ?UInt8 {
        let (next, byte, flags) = DECODE_TABLE[this.state][Int64(src)]
        if ((flags & ERROR )== ERROR) {
            throw InvalidHuffmanCodeException()
        }
        var ret : ?UInt8 = None
        if((flags & DECODED )== DECODED) {
            ret = Some(byte)
        }
        this.state = next
        this.maybe_eos = (flags & MAYBE_EOS) == MAYBE_EOS
        return ret
    }

    func isFinal (): Bool {
        this.state == 0 || this.maybe_eos
    }
}

