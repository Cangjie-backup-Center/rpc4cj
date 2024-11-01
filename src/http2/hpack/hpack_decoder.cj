/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file The file declars the Decoder class.
 */

package rpc4cj.http2.hpack

internal import rpc4cj.http2.exceptions.*

/**
 * The enum Index type.
 */
public enum IndexType {
    | INCREMENTAL  /* Literal Header Field with Incremental Indexing */
    | NONE         /* Literal Header Field without Indexing*/
    | NEVER        /* Literal Header Field never Indexed*/

    /**
     * Indexed func.
     *
     * @return Bool
     */
    public func indexed(): Bool {
        return match (this) {
            case INCREMENTAL => true
            case NONE => false
            case NEVER => false
        }
    }

    /**
     * Sensitive func.
     *
     * @return Bool
     */
    public func sensitive(): Bool {
        return match (this) {
            case INCREMENTAL => false
            case NONE => false
            case NEVER => true
        }
    }
}

// 0b1000_0000 128 128
let INDEXD: (UInt8, UInt8) = (0b1000_0000, 0b0000_0000)
// 0b0100_0000 192 64
let LITERAL_WITH_INDEXING: (UInt8, UInt8) = (0b1100_0000, 0b0100_0000)
// 0b0010_0000 224 32
let SIZE_UPDATE: (UInt8, UInt8) = (0b1110_0000, 0b0010_0000)
// 0b0001_0000 240 16
let LITERAL_NEVER_INDEXED: (UInt8, UInt8) = (0b1111_0000, 0b0001_0000)
// 0b0000_0000 240 0
let LITERAL: (UInt8, UInt8) = (0b1111_0000, 0b0000_0000)

/**
 * The type Decoder.
 * Prefix 0000 and 0001, the difference is:
 * There is no need to update the representation. This field will not be updated to the dynamic table during this sending process; If there are multiple forwarding, the forwarding is not required
 * Update is absolutely not allowed. If the request is forwarded to the target multiple times, all the forwarding intermediaries must adopt the same processing scheme for this field
 * @author liyanqing14
 * @since 0.29.3
 */
public class Decoder <: ToString {
    private var dynTab: DynamicTables
    private var maxDynamicTableSizeChangeRequired: Bool = false
    private let lock: ReentrantMutex = ReentrantMutex()
    public var http2HeaderTableSize: Int64 = 4096

    public init(dynTab: DynamicTables) {
        this.dynTab = dynTab
    }

    /**
     * Instantiates a new New decode.
     *
     * @return Type of Decoder
     * @since 0.29.3
     */
    public static func newDecode(): Decoder {
        return Decoder(DynamicTables(4096))
    }

    public func toString(): String {
        return this.dynTab.toString()
    }

    public func clear(): Unit {
        this.dynTab.clear()
    }

    /**
     * Instantiates a new New decode.
     *
     * @param capa of Int64
     *
     * @return Type of Decoder
     * @since 0.29.3
     */
    public static func newDecode(capa: Int64): Decoder {
        return Decoder(DynamicTables(capa))
    }

    /**
     * Decode func.
     *       0   1   2  ... n-3 n-2 n-1  n
     *     +---+---+---+---+---+---+---+---+
     *     | b | b | b |...| b | b | b | b |
     *     +---+---+---+---+---+---+---+---+
     *       ^ ->
     *       i = i + 1
     * @return the func
     */
    public func decode(src: Array<UInt8>): Array<HeaderField> {
        synchronized(lock) {
            let headerBuf = ArrayList<HeaderField>()
            var i: Int64 = 0
            while (i < src.size && i != -1) {
                /*
                *       0   1   2   3   4   5   6   7
                *     +---+---+---+---+---+---+---+---+
                *     | 1 |       Max size (7+)       |
                *     +---+---------------------------+
                */
                if ((src[i] & INDEXD[0]) != INDEXD[1]) {
                    i = this.parseFieldIndexed(src, i, headerBuf)
                }
                /*
                *       0   1   2   3   4   5   6   7
                *     +---+---+---+---+---+---+---+---+
                *     | 0 | 1 |   Max size (6+)       |
                *     +---+---------------------------+
                */
                else if ( (src[i] & LITERAL_WITH_INDEXING[0]) == LITERAL_WITH_INDEXING[1]) {
                    i = this.parseFieldLiteral(src, i, HpkConf.INDEXD_TRUE, INCREMENTAL, headerBuf)
                }
                /*
                *       0   1   2   3   4   5   6   7
                *     +---+---+---+---+---+---+---+---+
                *     | 0 | 0 | 1 |   size update     |
                *     +---+---------------------------+
                */
                else if ( (src[i] & SIZE_UPDATE[0] ) == SIZE_UPDATE[1]) {
                    i = this.parseUpdateDynamicTableSize(src, i)
                }
                /*
                *       0   1   2   3   4   5   6   7
                *     +---+---+---+---+---+---+---+---+
                *     | 0 | 0 | 0 | 1 |  size (4+)    |
                *     +---+---------------------------+
                */
                else if ((src[i] & LITERAL_NEVER_INDEXED[0]) == LITERAL_NEVER_INDEXED[1]) {
                    i = this.parseFieldLiteral(src, i, HpkConf.INDEXD_NEVER, NEVER, headerBuf)
                }
                /*
                *       0   1   2   3   4   5   6   7
                *     +---+---+---+---+---+---+---+---+
                *     | 0 | 0 | 0 | 0 |  size (4+)    |
                *     +---+---------------------------+
                */
                else if ((src[i] & LITERAL[0]) == LITERAL[1]) {
                    i = this.parseFieldLiteral(src, i, HpkConf.INDEXD_NONE, NONE, headerBuf)
                }
            }
            return unsafe {headerBuf.getRawArray()[0..headerBuf.size]}
        }
    }

    var targetIndex = -1
    var tableUpdateIndex = 0

    public func decode(src: Array<UInt8>, target: Array<HeaderField>): Int64 {
        synchronized(lock) {
            if (target.size == 0) {
                return -1
            }
            targetIndex = -1
            tableUpdateIndex = 0
            var i: Int64 = 0
            while (i < src.size && i != -1) {
                if ((src[i] & INDEXD[0]) != INDEXD[1]) {
                    i = this.parseFieldIndexed(src, i, target)
                }
                else if ( (src[i] & LITERAL_WITH_INDEXING[0]) == LITERAL_WITH_INDEXING[1]) {
                    i = this.parseFieldLiteral(src, i, HpkConf.INDEXD_TRUE, INCREMENTAL, target)
                }
                else if ( (src[i] & SIZE_UPDATE[0] ) == SIZE_UPDATE[1]) {
                    i = this.parseUpdateDynamicTableSize(src, i)
                }
                else if ((src[i] & LITERAL_NEVER_INDEXED[0]) == LITERAL_NEVER_INDEXED[1]) {
                    i = this.parseFieldLiteral(src, i, HpkConf.INDEXD_NEVER, NEVER, target)
                }
                else if ((src[i] & LITERAL[0]) == LITERAL[1]) {
                    i = this.parseFieldLiteral(src, i, HpkConf.INDEXD_NONE, NONE, target)
                }
            }
            return this.targetIndex
        }
    }

    /**
     *   Maximum Dynamic Table Size Change.
     *       0   1   2   3   4   5   6   7
     *     +---+---+---+---+---+---+---+---+
     *     | 0 | 0 | 1 |   Max size (5+)   |
     *     +---+---------------------------+
     */
    public func parseUpdateDynamicTableSize(src: Array<UInt8>, index: Int64): Int64 {
        if (index != tableUpdateIndex) {
            throw DynamicTableSizeUpdateException()
        }
        if (index >= src.size) {
            return -1
        }
        let (idx, newIdx) = readVarInt(src, index, HpkConf.CHANGE_TABLE)
        if (idx > http2HeaderTableSize) {
            throw DynamicTableSizeUpdateException()
        }
        this.dynTab.setCapacity(UInt32(idx))
        tableUpdateIndex = newIdx
        return newIdx
    }


    public func updateMaxSize(size: UInt32): Unit {
        let len: UInt32 = size - UInt32(HeaderStaticTable.capacity)
        if (!this.maxDynamicTableSizeChangeRequired) {
            let isSetCap: Bool = this.dynTab.setCapacity(len)
            if (isSetCap) {
                this.maxDynamicTableSizeChangeRequired = true
            }
        }
    }

    /**
     * Parse field literal func.
     *       0   1   2   3   4   5   6   7
     *     +---+---+---+---+---+---+---+---+
     *     | 0 | 1 |   Max size (6+)       |
     *     +---+---------------------------+
     *
     *       0   1   2   3   4   5   6   7
     *     +---+---+---+---+---+---+---+---+
     *     | 0 | 0 | 0 | 0 |  size (4+)    |
     *     +---+---------------------------+
     *
     *       0   1   2   3   4   5   6   7
     *     +---+---+---+---+---+---+---+---+
     *     | 0 | 0 | 0 | 1 |  size (4+)    |
     *     +---+---------------------------+
     * @return the func
     */
    protected func parseFieldLiteral(src: Array<UInt8>, index: Int64, N: Int64, that: IndexType, buf: ArrayList<HeaderField>): Int64 {
        if (index >= src.size) {
            return -1
        }
        let (idx, newIdx) = readVarInt(src, index, N)
        var (name, newIndex) = if (idx > 0) {
            (this.getHeader(idx).name, newIdx)
        } else {
            this.readString(src, newIdx)
        }
        let (value, len) = this.readString(src, newIndex)
        newIndex = len
        let header: HeaderField = HeaderField(name, value, that.sensitive())
        let (indexA, indexB) = this.dynTab.search(name, value)
        if (indexA < 0 || indexB < 0) {
            this.dynTab.add(header)
        }
        buf.append(header)
        return newIndex
    }

    protected func parseFieldLiteral(src: Array<UInt8>, index: Int64, N: Int64, that: IndexType, buf: Array<HeaderField>): Int64 {
        if (index >= src.size) {
            return -1
        }
        let (idx, newIdx) = readVarInt(src, index, N)
//        var newIndex = newIdx
//        var name: String = ""
        var (name, newIndex) = if (idx > 0) {
            (this.getHeader(idx).name, newIdx)
        } else {
            this.readString(src, newIdx)
        }
        let (value, len) = this.readString(src, newIndex)
        newIndex = len
        let header: HeaderField = HeaderField(name, value, that.sensitive())
        if (that.indexed()) {
            this.dynTab.add(header)
        }
        this.targetIndex ++
        buf[targetIndex] = header
        return newIndex
    }

    /**
     *    value is not in the table.
     *       0   1   2   3   4   5   6   7
     *     +---+---+-----------------------+
     *     | H |     Value Length (7+)     |
     *     +---+---------------------------+
     *     | Value String (Length octets)  |
     *     +-------------------------------+
     *
     *    Huffman encoding is greater than the length of the string and uses ascII directly
     *       0   1   2   3   4   5   6   7
     *     +---+---+-----------------------+
     *     | 0 |     Value Length (7+)     |
     *     +---+---------------------------+
     *     |           ASCII               |
     *     +-------------------------------+
     */
    protected func readString(src: Array<UInt8>, i: Int64): (String, Int64) {
        if (i >= src.size) {
            return ("", -1)
        }
        var index = i
        let (len, idx) = readVarInt(src, index, HpkConf.INDEXD_SUCCESS)
        // ascii
        var length = len + idx
        let strArr = if ((src[i] & HpkConf.CONST_128_U8)== 0) {
            index++
            if (index == length) {
                return ("", length)
            }
            src[index..length]
        } else {  // HUFFMAN
            let arr = Array<UInt8>((length - idx) * 2, repeat: 0)
            let (arrSize, str) = huff_decode(src[idx..length], arr)
            match (str) {
                case Some(v) => throw InvalidHuffmanCodeException(v)
                case None => ()
            }
            arr[0..arrSize]
        }
        return (String.fromUtf8(strArr), length)
    }

    /**
     *       0   1   2   3   4   5   6   7
     *     +---+---+---+---+---+---+---+---+
     *     | 1 |       Max size (7+)       |
     *     +---+---------------------------+
     */
    protected func parseFieldIndexed(src: Array<UInt8>, index: Int64, buf: ArrayList<HeaderField>): Int64 {
        if (src.size <= index) {
            return -1
        }
        let (idx, newIndex) = readVarInt(src, index, HpkConf.INDEXD_SUCCESS)
        buf.append(this.getHeader(idx))
        return newIndex
    }

    protected func parseFieldIndexed(src: Array<UInt8>, index: Int64, buf: Array<HeaderField>): Int64 {
        if (src.size <= index) {
            return -1
        }
        let (idx, newIndex) = readVarInt(src, index, HpkConf.INDEXD_SUCCESS)
        targetIndex++
        buf[targetIndex] = this.getHeader(idx)
        return newIndex
    }

    /**
     * An integer is used to indicate a name index, header field index, or string length.
     * Integers indicate that you can start anywhere within eight bytes. To optimize processing,
     * integer representations always end at the end of the octet.
     *      0   1   2   3   4   5   6   7
     *    +---+---+---+---+---+---+---+---+
     *    | ? | ? | ? | 1   1   1   1   1 |
     *    +---+---+---+-------------------+
     *    | 1 |    Value-(2^N-1) LSB      |
     *    +---+---------------------------+
     *                   ...
     *    +---+---------------------------+
     *    | 0 |    Value-(2^N-1) MSB      |
     *    +---+---------------------------+
     */
    @OverflowWrapping
    protected func readVarInt(src: Array<UInt8>, index: Int64, N: Int64): (Int64, Int64) {
        var indexVar: Int64 = index
        if (src.size <= indexVar || N <= 0 || N > HpkConf.BYTE_SIZE) {
            throw HpackException()
        }
        var srci: Int64 = Int64(src[indexVar])
        indexVar++
        if (N < HpkConf.BYTE_SIZE) {
            srci &= (1 << N) - 1
        }
        if (srci < (1 << N) - 1) {
            return (srci, indexVar)
        }
        var bit = 0
        for (i in indexVar..src.size) {
            indexVar++
            srci += Int64(src[i] & HpkConf.CONST_127_U8) << bit
            bit += HpkConf.VAILD_BIT
            if (bit >= HpkConf.CONST_63_I64) {
                throw HpackException()
            }
            if ((src[i] & HpkConf.CONST_128_U8) == 0) {
                break
            }
        }
        return (srci, indexVar)
    }

    /**
     * Get header func.
     *
     * @return HeaderField
     */
    protected func getHeader(index: Int64): HeaderField {
        if (index <= 0) {
            throw IndexOutOfBoundsException()
        }
        if (index <= HpkConf.STATIC_TABLE_SIZE) {
            return HeaderStaticTable.getIndex(index)
        }
        return this.dynTab.getEntry(index)
    }
}

