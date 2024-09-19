/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file The file declars the HeaderField class.
 */

package rpc4cj.http2.hpack

internal import std.collection.*
internal import std.runtime.*

/**
 * The type Header field.
 */
public struct HeaderField {
    public let name: String
    public let value: String
    public let sensitive: Bool

    /**
     * Instantiates a new Init.
     *
     * @param n of String
     * @param v of String
     * @param s of Bool
     * @since 0.29.3
     */
    public init(n: String, v: String, s: Bool) {
        this.name = n
        this.value = v
        this.sensitive = s
    }

    /**
     * Instantiates a new Init.
     *
     * @param n of String
     * @param v of String
     * @since 0.29.3
     */
    public init(n: String, v: String) {
        this.name = n
        this.value = v
        this.sensitive = false
    }

    /**
     * Instantiates a new Init.
     *
     * @param n of String
     * @param s of Bool
     * @since 0.29.3
     */
    public init(n: String, s: Bool) {
        this.name = n
        this.value = ""
        this.sensitive = s
    }

    /**
     * Instantiates a new Init.
     *
     * @param n of String
     * @since 0.29.3
     */
    public init(n: String) {
        this.name = n
        this.value = ""
        this.sensitive = false
    }

    /**
     * Size func.
     *
     * @return Type of Int64
     * @since 0.29.3
     */
    public func size(): Int64{
        return this.name.size + this.value.size + HpkConf.CONST_32_I64
    }

    
    public func isPseudo(): Bool {
        return this.name.size != 0 && this.name.startsWith(":")
    }
}

/**
 * The extend HeaderField.
 */
extend HeaderField <: ToString {
    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.29.3
     */
    public func toString(): String{
        return "${name}: ${value} [${sensitive}]"
    }
}

/**
 * The type Header static table.
 */
public class HeaderStaticTable {
    public static let capacity: Int64 = 61
    private static let staticTable: Array<HeaderField> =
        [
            /* 1 */  HeaderField(":authority"),
            /* 2 */  HeaderField(":method", "GET"),
            /* 3 */  HeaderField(":method", "POST"),
            /* 4 */  HeaderField(":path", "/"),
            /* 5 */  HeaderField(":path", "/index.html"),
            /* 6 */  HeaderField(":scheme", "http"),
            /* 7 */  HeaderField(":scheme", "https"),
            /* 8 */  HeaderField(":status", "200"),
            /* 9 */  HeaderField(":status", "204"),
            /* 10 */ HeaderField(":status", "206"),
            /* 11 */ HeaderField(":status", "304"),
            /* 12 */ HeaderField(":status", "400"),
            /* 13 */ HeaderField(":status", "404"),
            /* 14 */ HeaderField(":status", "500"),
            /* 15 */ HeaderField("accept-charset"),
            /* 16 */ HeaderField("accept-encoding", "gzip, deflate"),
            /* 17 */ HeaderField("accept-language"),
            /* 18 */ HeaderField("accept-ranges"),
            /* 19 */ HeaderField("accept"),
            /* 20 */ HeaderField("access-control-allow-origin"),
            /* 21 */ HeaderField("age"),
            /* 22 */ HeaderField("allow"),
            /* 23 */ HeaderField("authorization"),
            /* 24 */ HeaderField("cache-control"),
            /* 25 */ HeaderField("content-disposition"),
            /* 26 */ HeaderField("content-encoding"),
            /* 27 */ HeaderField("content-language"),
            /* 28 */ HeaderField("content-length"),
            /* 29 */ HeaderField("content-location"),
            /* 30 */ HeaderField("content-range"),
            /* 31 */ HeaderField("content-type"),
            /* 32 */ HeaderField("cookie"),
            /* 33 */ HeaderField("date"),
            /* 34 */ HeaderField("etag"),
            /* 35 */ HeaderField("expect"),
            /* 36 */ HeaderField("expires"),
            /* 37 */ HeaderField("from"),
            /* 38 */ HeaderField("host"),
            /* 39 */ HeaderField("if-match"),
            /* 40 */ HeaderField("if-modified-since"),
            /* 41 */ HeaderField("if-none-match"),
            /* 42 */ HeaderField("if-range"),
            /* 43 */ HeaderField("if-unmodified-since"),
            /* 44 */ HeaderField("last-modified"),
            /* 45 */ HeaderField("link"),
            /* 46 */ HeaderField("location"),
            /* 47 */ HeaderField("max-forwards"),
            /* 48 */ HeaderField("proxy-authenticate"),
            /* 49 */ HeaderField("proxy-authorization"),
            /* 50 */ HeaderField("range"),
            /* 51 */ HeaderField("referer"),
            /* 52 */ HeaderField("refresh"),
            /* 53 */ HeaderField("retry-after"),
            /* 54 */ HeaderField("server"),
            /* 55 */ HeaderField("set-cookie"),
            /* 56 */ HeaderField("strict-transport-security"),
            /* 57 */ HeaderField("transfer-encoding"),
            /* 58 */ HeaderField("user-agent"),
            /* 59 */ HeaderField("vary"),
            /* 60 */ HeaderField("via"),
            /* 61 */ HeaderField("www-authenticate")
        ]

    private static let hashStaticTable: HashMap<String, Array<Int64>> =  HashMap<String, Array<Int64>>(
            /* 1 */ [(":authority", [1]),
            /* 2 */  (":method", [2, 3]),
            /* 4 */  (":path", [4, 5]),
            /* 6 */  (":scheme", [6, 7]),
            /* 8 */  (":status", [8, 9, 10, 11, 12, 13, 14]),
            /* 15 */ ("accept-charset", [15]),
            /* 16 */ ("accept-encoding", [16]),
            /* 17 */ ("accept-language", [17]),
            /* 18 */ ("accept-ranges", [18]),
            /* 19 */ ("accept", [19]),
            /* 20 */ ("access-control-allow-origin", [20]),
            /* 21 */ ("age", [21]),
            /* 22 */ ("allow", [22]),
            /* 23 */ ("authorization", [23]),
            /* 24 */ ("cache-control", [24]),
            /* 25 */ ("content-disposition", [25]),
            /* 26 */ ("content-encoding", [26]),
            /* 27 */ ("content-language", [27]),
            /* 28 */ ("content-length", [28]),
            /* 29 */ ("content-location", [29]),
            /* 30 */ ("content-range", [30]),
            /* 31 */ ("content-type", [31]),
            /* 32 */ ("cookie", [32]),
            /* 33 */ ("date", [33]),
            /* 34 */ ("etag", [34]),
            /* 35 */ ("expect", [35]),
            /* 36 */ ("expires", [36]),
            /* 37 */ ("from", [37]),
            /* 38 */ ("host", [38]),
            /* 39 */ ("if-match", [39]),
            /* 40 */ ("if-modified-since", [40]),
            /* 41 */ ("if-none-match", [41]),
            /* 42 */ ("if-range", [42]),
            /* 43 */ ("if-unmodified-since", [43]),
            /* 44 */ ("last-modified", [44]),
            /* 45 */ ("link", [45]),
            /* 46 */ ("location", [46]),
            /* 47 */ ("max-forwards", [47]),
            /* 48 */ ("proxy-authenticate", [48]),
            /* 49 */ ("proxy-authorization", [49]),
            /* 50 */ ("range", [50]),
            /* 51 */ ("referer", [51]),
            /* 52 */ ("refresh", [52]),
            /* 53 */ ("retry-after", [53]),
            /* 54 */ ("server", [54]),
            /* 55 */ ("set-cookie", [55]),
            /* 56 */ ("strict-transport-security", [56]),
            /* 57 */ ("transfer-encoding", [57]),
            /* 58 */ ("user-agent", [58]),
            /* 59 */ ("vary", [59]),
            /* 60 */ ("via", [60]),
            /* 61 */ ("www-authenticate", [61])]
    )

    /**
     * Get index func.
     *
     * @return the HeaderField
     */
    public static func getIndex(index: Int64): HeaderField {
        if (index <= 0 || index > staticTable.size) {
            throw HpackStaticTableOutOfBoundsException()
        }
        return staticTable[index - 1]
    }

    /**
     * Get index name func.
     *
     * @return the String
     */
    /* return */
    public static func getIndexName(index: Int64): String {
        if (index <= 0 || index > staticTable.size) {
            throw HpackStaticTableOutOfBoundsException()
        }
        return staticTable[index - 1].name
    }

    /**
     * Search full func.
     *
     * @return the Int64 * Int64
     */
    public static func searchFull(f: HeaderField): (Int64, Int64) {
        match (hashStaticTable.get(f.name)) {
            case Some(v) => 
                for (i in 0..v.size where f.value == staticTable[v[i] - 1].value) {
                    return (v[i], v[i])
                }
                return (v[0], -1)
            case None => return (-1, -1)
        }
    }
}

let MAX_INT: Int64 = 0xFFFFFFFF
let MIN_INT: Int64 = 0

/**
 * The type Dynamic tables.
 *
 * Dynamic table size = (sum of bytes per Header +32) * number of key-value pairs
 */
public open class DynamicTables {
    protected static let NULL: Option<HeaderField> = None
    protected var dynamicArr: Array<Option<HeaderField>>
    protected var head: Int64
    protected var tail: Int64
    protected var mySize: Int64
    protected var myCapacity: Int64
    protected var hashDynamicTable: HashMap<String, ArrayList<Int64>> // <name, indexs>
    
    /**
     * Instantiates a new Init.
     */
    public init (bs: Int64) {
        if (MemoryInfo.maxHeapSize - MemoryInfo.heapPhysicalMemory <= bs) {
            throw IllegalArgumentException("Create object exceeds heap memory size: ${bs}")
        }
        if (bs < MIN_INT || bs > MAX_INT) {
            throw IllegalArgumentException("invalid value: ${bs}")
        }
        this.myCapacity = bs
        var maxEntries: Int64 = bs / HpkConf.CONST_32_I64
        if ((bs - HpkConf.CONST_32_I64 * maxEntries) != 0) {
            maxEntries++
        }
        this.dynamicArr = Array<Option<HeaderField>>(maxEntries, repeat: NULL)
        this.head = 0
        this.tail = 0
        this.mySize = 0
        this.myCapacity = bs
        this.hashDynamicTable = HashMap<String, ArrayList<Int64>>()
    }

    /**
     * Size func.
     *
     * @return the Int64
     */
    public func size() : Int64 {
        return this.mySize
    }

    /**
     * Capacity func.
     *
     * @return the Int64
     */
    public func capacity() : Int64 {
        return this.myCapacity
    }

    /**
     * Length func.
     *
     * @return the Int64
     */
    public func length() : Int64 {
        return if (this.head < this.tail) {
            this.dynamicArr.size + this.head - this.tail
        } else {
            this.head - this.tail
        }
    }

    /**
     * Add func.
     * It is not an error to try to add an entry larger than the maximum size;
     * Attempting to add an entry larger than the maximum size causes the table to
     * empty all existing entries and results in an empty table.
     *
     * @return the Unit
     */
    public func add(header: HeaderField): Unit {
        let headerSize: Int64 = header.size();
        if (headerSize > this.myCapacity) {
            this.clear()
            return
        }
        while (this.myCapacity - this.mySize < headerSize) {
            this.remove()
        }
        this.dynamicArr[head] = header
        match (this.hashDynamicTable.get(header.name)) {
            case Some(v) => v.append(head)
            case None => 
                let list = ArrayList<Int64>()
                list.append(head)
                this.hashDynamicTable[header.name] = list
        }
        this.head++
        this.mySize += headerSize;
        if (this.head == dynamicArr.size) {
            this.head = 0;
        }
    }

    /**
     * Get entry func.
     *
     * @return the HeaderField
     */
    public func getEntry(ind: Int64): HeaderField {
        let index = ind - 62
        if (index < 0 || index > length() || this.length() == 0) {
             throw HpackDynamicTableOutOfBoundsException()
        }
        let i: Int64 = this.head - 1 - index
        if (i < 0 ) {
            return dynamicArr[i + dynamicArr.size].getOrThrow()
        } else if (i >=0 ){
            return dynamicArr[i].getOrThrow()
        }
        throw NoneValueException()
    }

    /**
     * Get header func.
     *
     * @return the func
     */
    public func getHeader(ind: Int64): Option<HeaderField> {
        let index = ind - 62
        if (index < 0 || index > length() || this.length() == 0) {
            throw HpackDynamicTableOutOfBoundsException("index ${index} out of bounds for length ${this.length()}")
        }
        let i: Int64 = index + this.tail
        if (i < 0) {
            return dynamicArr[i + dynamicArr.size]
        } else {
            return dynamicArr[i]
        }
    }

    /**
     * Remove func.
     *
     * @return the Option<HeaderField>
     */
    public func remove(): Option<HeaderField>{
        match (this.dynamicArr[this.tail]) {
            case None => return None
            case Some(v) => 
                this.mySize = this.mySize - v.size()
                let list = this.hashDynamicTable[v.name]
                var index = 0
                for (ind in list) {
                    if (ind == tail) {
                        break
                    }
                    index ++
                }
                if (list.size == 1) {
                    this.hashDynamicTable.remove(v.name)
                } else {
                    list.remove(index)
                }
                this.dynamicArr[this.tail] = NULL
                this.tail++
                if (this.tail == this.dynamicArr.size) {
                    this.tail = 0
                }
                return v
        }
    }

    /**
     * Clear func.
     *
     * @return the Unit
     */
    public func clear(): Unit {
        while (this.tail != this.head) {
            this.dynamicArr[this.tail] = NULL
            this.tail++
            if (this.tail == this.dynamicArr.size) {
                this.tail = 0
            }
        }
        this.head = 0
        this.tail = 0
        this.mySize = 0
        this.hashDynamicTable = HashMap<String, ArrayList<Int64>>()
    }

    /**
     * Set capacity func.
     *
     * @return the Bool
     */
    /* size <= 0xFFFF_FFFF */
    public func setCapacity(s: UInt32): Bool {
        let newSize: Int64 = Int64(s)
        if (newSize == this.myCapacity) {
            return false
        }
        this.myCapacity = newSize
        if (newSize == 0) {
            this.clear()
            return false
        } else {
            while (this.mySize > newSize) {
                this.remove()
            }
        }
        /* set size*/
        var maxEntries: Int64 = newSize / HpkConf.CONST_32_I64
        if ((newSize - HpkConf.CONST_32_I64 * maxEntries) != 0) {
            maxEntries++
        }
        if (this.dynamicArr.size == maxEntries) {
            return false
        }
        let newFields: Array<Option<HeaderField>> = Array<Option<HeaderField>>(maxEntries, repeat: NULL)
        this.hashDynamicTable.clear()
        let len: Int64 = this.length()
        var cur: Int64 = this.tail
        for (i in 0..len) {
            newFields[i] = this.dynamicArr[cur]
            let name = this.dynamicArr[cur].getOrThrow().name
            match (this.hashDynamicTable.get(name)) {
                case Some(v) => v.append(i)
                case None => 
                    let list = ArrayList<Int64>()
                    list.append(i)
                    this.hashDynamicTable[name] = list
            }
            cur++
            if (cur == this.dynamicArr.size) {
                cur = 0  // ring array set to 0 index
            }
        }
        this.tail = 0
        this.head = this.tail + len
        this.dynamicArr = newFields
        return true
    }

    /**
     * Search func.
     *
     * @return the Int64*Int64*Bool
     */
    public func search(f: HeaderField) : (Int64, Int64) {
        return this.search(f.name, f.value)
    }

    protected func search(name: String, value: String) : (Int64, Int64) {
        let offset = if (this.tail > this.head) {
            this.dynamicArr.size - this.tail + this.head
        } else {
            this.head - this.tail
        }
        match (this.hashDynamicTable.get(name)) {
            case Some(v) => 
                for (i in 0..v.size) {
                    let field = dynamicArr[v[i]].getOrThrow()
                    if (value == field.value) {
                        return (offset - v[i] + 61, offset - v[i] + 61)
                    }
                }
                return (offset - v[0] + 61, -1)
            case None => return (-1, -1)
        }
    }
}

extend DynamicTables <: ToString {
    public func toString(): String {
        var str = ""
        var index = 62
        for (i in this.head..=this.tail:-1 ) {
            match ( dynamicArr[i]) {
                case Some(v) =>
                    v 
                    str += "${index}=[${dynamicArr[i].toString()}]\r\n"
                    index ++
                case None => ()
            }
        }
        return str
    }
}
