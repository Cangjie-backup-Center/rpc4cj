/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file The file declars the Encoder class.
 */
package rpc4cj.http2.hpack

internal import rpc4cj.http2.buffer.*
internal import std.sync.*

/**
 * The type Encoder.
 * @author liyanqing14
 * @since 0.29.3
 */
public class Encoder <: ToString {
    public var dynTab: DynamicTables
    public var minSize: Int64
    private var tableSizeUpdate: Bool
    private let lock: ReentrantMutex = ReentrantMutex()
    /* init empty encoder */
    protected init(dynTab: DynamicTables, minSize: Int64) {
        this.dynTab = dynTab
        this.minSize = minSize
        this.tableSizeUpdate = false
    }

    public init(dynTab: DynamicTables) {
        this(dynTab, dynTab.capacity())
    }

    /**
     * New encoder func.
     *
     * @return the Encoder
     */
    /* init encoder */
    public static func newEncoder(): Encoder{
        return Encoder(DynamicTables(4096), 4096)
    }

    /**
     * New encoder func.
     *
     * @return the Encoder
     */
    public static func newEncoder(maxSize: Int64): Encoder{
        return Encoder(DynamicTables(maxSize), maxSize)
    }

    /**
     * Encode func.
     *
     * @return the Array<UInt8>
     */
    public func encode(headers: Collection<HeaderField>): Array<UInt8> {
        synchronized(lock) {
            let myBuffer = ArrayList<UInt8>(256)
            if (this.tableSizeUpdate) {
                this.updateMaxSize(UInt32(this.minSize))
                addTableSize(UInt32(this.minSize), myBuffer)
                this.tableSizeUpdate = true
            }
            for (header in headers) {
                var (keyIndex, keyValueIndex): (Int64, Int64) = doReadAndHandleFull(header)
                if (keyValueIndex > 0) {
                    addIndexed(UInt64(keyValueIndex), myBuffer)
                } else {
                    let canIndex: Bool = canIndex(header)
                    if (canIndex) {
                        this.dynTab.add(header)
                    }
                    if (keyIndex <= 0) {
                        addNewField(header, canIndex, myBuffer)
                    } else {
                        addIndexedName(header, keyIndex, canIndex, myBuffer)
                    }
                }
            }
            return unsafe { myBuffer.getRawArray()[0..myBuffer.size] }
        }
    }

    /**
     * Update max size func.
     *
     * @return the Unit
     */
    public func updateMaxSize(size: UInt32): Unit {
        let len: UInt32 = size - UInt32(HeaderStaticTable.capacity)
        if (!this.tableSizeUpdate) {
            if (this.dynTab.setCapacity(len)) {
                this.tableSizeUpdate = true
            }
        }
    }

    public func toString(): String {
        return this.dynTab.toString()
    }

    public func clear(): Unit {
        this.dynTab.clear()
    }

    /**
     * Can index func.
     *
     * @return the func
     */
    func canIndex(f: HeaderField): Bool {
        return !f.sensitive && f.size() < this.dynTab.capacity()
    }

    func doReadAndHandleFull(f: HeaderField): (Int64, Int64) {
        let (keyIndex, kvIndex) = HeaderStaticTable.searchFull(f)
        if (keyIndex > 0 && kvIndex > 0) {
            return (keyIndex, kvIndex)
        }
        let (dykeyIndex, dykvIndex) = this.dynTab.search(f)
        if (keyIndex > 0 && dykeyIndex > 0) {
            return (keyIndex, dykvIndex)
        } else if (keyIndex > 0 && dykeyIndex < 0) {
            return (keyIndex, kvIndex)
        } else if (keyIndex < 0 && dykvIndex > 0) {
            return (dykeyIndex, dykvIndex)
        } else if (keyIndex < 0 && dykeyIndex > 0) {
            return (dykeyIndex, dykvIndex)
        } 
        return (keyIndex, kvIndex)
    }

    /**
     * Add indexed func.
     *       0   1   2   3   4   5   6   7
     *     +---+---+---+---+---+---+---+---+
     *     | 1 |       Max size (7+)       |
     *     +---+---------------------------+
     * @return the func
     */
    func addIndexed(i: UInt64, myBuffer: ArrayList<UInt8>) {
        let first: Int64 = myBuffer.size
        addByteInt(HpkConf.VAILD_BIT, i, myBuffer)
        myBuffer[first] |= HpkConf.CONST_128_U8
    }

    /**
     * Literal Header Field without Indexing – New Name.
     *     0   1   2   3   4   5   6   7
     *   +---+---+---+---+---+---+---+---+
     *   | 0 | 0 | 0 | 0 |       0       |
     *   +---+---+-----------------------+
     *   | H |     Name Length (7+)      |
     *   +---+---------------------------+
     *   |  Name String (Length octets)  |
     *   +---+---------------------------+
     *   | H |     Value Length (7+)     |
     *   +---+---------------------------+
     *   | Value String (Length octets)  |
     *   +-------------------------------+
     *
     * Literal Header Field Never Indexed – New Name
     *    0   1   2   3   4   5   6   7
     *  +---+---+---+---+---+---+---+---+
     *  | 0 | 0 | 0 | 1 |       0       |
     *  +---+---+-----------------------+
     *  | H |     Name Length (7+)      |
     *  +---+---------------------------+
     *  |  Name String (Length octets)  |
     *  +---+---------------------------+
     *  | H |     Value Length (7+)     |
     *  +---+---------------------------+
     *  | Value String (Length octets)  |
     *  +-------------------------------+
     *
     */
    func addNewField(f: HeaderField, indexing: Bool, myBuffer: ArrayList<UInt8>){
        myBuffer.append(encodeTypeByte(indexing, f.sensitive))
        addHpackString(f.name, myBuffer)
        addHpackString(f.value, myBuffer)
    }

    /**
     *   Maximum Dynamic Table Size Change.
     *       0   1   2   3   4   5   6   7
     *     +---+---+---+---+---+---+---+---+
     *     | 0 | 0 | 1 |   Max size (5+)   |
     *     +---+---------------------------+
     */
    func addTableSize(v: UInt32, myBuffer: ArrayList<UInt8>) {
        let len: Int64 = myBuffer.size
        addByteInt(HpkConf.CHANGE_TABLE, UInt64(v), myBuffer)
        myBuffer[len] |= HpkConf.CONST_32_U8
    }

    /**
     * Add indexed name func.
     *
     * @return the func
     */
    func addIndexedName(field: HeaderField, index: Int64, canIndex: Bool, myBuffer: ArrayList<UInt8>) {
        let first: Int64 = myBuffer.size
        let N: Int64 = if (canIndex) {
            HpkConf.INDEXD_TRUE        //  | ? | ? | 1 | 1 | 1 | 1 | 1 | 1 |
        } else {
            HpkConf.INDEXD_NONE        //  | ? | ? | ? | ? | 1 | 1 | 1 | 1 |
        }
        addByteInt(N, UInt64(index), myBuffer)
        myBuffer[first] |= encodeTypeByte(canIndex, field.sensitive)
        addHpackString(field.value, myBuffer)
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
     *     | ascII                         |
     *     +-------------------------------+
     *     | ........                      |
     *     +-------------------------------+
     */
    func addHpackString(str: String, myBuffer: ArrayList<UInt8>) {
        let strArr = str.toArray()
        let len: Int64 = huff_encode_count(strArr)
        if (len < str.toArray().size) {
            let first: Int64 = myBuffer.size
            addByteInt(7, UInt64(len), myBuffer)
            huff_encode(myBuffer, strArr)
            myBuffer[first] |= 0x80
        } else {
            myBuffer.append(UInt8(strArr.size))
            myBuffer.appendAll(strArr)
        }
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
    func addByteInt(N: Int64, v: UInt64, myBuffer: ArrayList<UInt8>) {
        let line: UInt8 = UInt8((1 << N) - 1)
        if (v < UInt64(line)) {
            myBuffer.append(UInt8(v))
            return
        }
        var n: UInt64 = v - UInt64(line)
        myBuffer.append(line)
        while (n >= 128) {
            myBuffer.append(UInt8(n & 0x7f | 0x80))
            n >>= 7    // n = n / 128
        }
        myBuffer.append(UInt8(n))
    }

    /**
     * A text header field that is not indexed
     *   0   1   2   3   4   5   6   7
     *  +---+---+---+---+---+---+---+---+
     *  | 0 | 0 | 0 | 1 |  Index (4+)   |
     *  +---+---+-----------------------+
     *
     * A text header field with an incremental index
     *   0   1   2   3   4   5   6   7
     *  +---+---+---+---+---+---+---+---+
     *  | 0 | 1 |      Index (6+)       |
     *  +---+---+-----------------------+
     *
     * A text header field without an index.
     *   0   1   2   3   4   5   6   7
     *  +---+---+---+---+---+---+---+---+
     *  | 0 | 0 | 0 | 0 |       0       |
     *  +---+---+-----------------------+
     */
    func encodeTypeByte(indexing: Bool, sensitive: Bool) : UInt8{
        if (sensitive) {
            return 0x10
        }
        if (indexing) {
            return 0x40
        }
        return 0
    }
}
