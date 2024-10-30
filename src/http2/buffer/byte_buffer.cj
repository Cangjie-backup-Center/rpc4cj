/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the RpcByteBuffer class.
 */
package rpc4cj.http2.buffer

/**
 * The class is RpcByteBuffer inherited from Buffer & ToString & Hashable & Equatable<Buffer>
 * @author liyanqing14
 * @since 0.32.5
 */
public abstract class RpcByteBuffer <: Buffer & ToString & Hashable & Equatable<Buffer>  {

    let hb: Array<Byte> 

    let offset: Int64
    
    init (mark: Int64, position: Int64, limit: Int64, capacity: Int64, hbs: Array<Byte>, offset: Int64) {
        super(mark, position, limit, capacity)
        this.hb = hbs
        this.offset = offset
    }

    /**
     * The Function is allocate
     *
     * @param capacity of Int64
     *
     * @return Type of RpcByteBuffer
     * @since 0.32.5
     */
    public static func allocate(capacity: Int64): RpcByteBuffer {
        if (capacity < 0) {
            throw IllegalArgumentException()
        }
        return HeapByteBuffer(capacity, capacity)
    }

    /**
     * The Function is wrap
     *
     * @param array of Array<UInt8>
     * @param offset of Int64
     * @param length of Int64
     *
     * @return Type of RpcByteBuffer
     * @since 0.32.5
     */
    public static func wrap(array: Array<UInt8>, offset: Int64, length: Int64): RpcByteBuffer {
        try{
            return HeapByteBuffer(array,offset,length)
        } catch (e: IllegalArgumentException) {
            throw IndexOutOfBoundsException()
        }
    }

    /**
     * The Function is wrap
     *
     * @param array of Array<UInt8>
     *
     * @return Type of RpcByteBuffer
     * @since 0.32.5
     */
    public static func wrap(array: Array<UInt8>): RpcByteBuffer {
        return wrap(array, 0, array.size)
    }

    /**
     * The Function is slice
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public func slice(): RpcByteBuffer

    /**
     * The Function is duplicate
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public func duplicate(): RpcByteBuffer

    /**
     * The Function is asReadOnlyBuffer
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public func asReadOnlyBuffer(): RpcByteBuffer

    /**
     * The Function is get
     *
     * @return Type of UInt8
     * @since 0.32.5
     */
    public func get(): UInt8

    /**
     * The Function is put
     *
     * @param b of UInt8
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public func put(b: UInt8): RpcByteBuffer

    /**
     * The Function is get
     *
     * @param index of Int64
     *
     * @return Type of UInt8
     * @since 0.32.5
     */
    public func get(index: Int64): UInt8

    /**
     * The Function is put
     *
     * @param index of Int64
     * @param b of UInt8
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public func put(index: Int64, b: UInt8): RpcByteBuffer

    public func putLong(value: Int64): RpcByteBuffer
    public func putInt(value: Int32): RpcByteBuffer
    public func putShort(value: Int16): RpcByteBuffer
    public func putUInt64(value: UInt64): RpcByteBuffer
    public func putUInt32(value: UInt32): RpcByteBuffer
    public func putUInt16(value: UInt16): RpcByteBuffer

    public func getLong(): Int64
    public func getInt(): Int32
    public func getShort(): Int16
    public func getUInt64(): UInt64
    public func getUInt32(): UInt32
    public func getUInt16(): UInt16
    /**
     * The Function is get
     *
     * @param dst of Array<UInt8>
     * @param offset of Int64
     * @param length of Int64
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public func get(dst: Array<UInt8>, offset: Int64, length: Int64) : RpcByteBuffer

    /**
     * The Function is get
     *
     * @param dst of Array<UInt8>
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public open func get(dst: Array<UInt8>): RpcByteBuffer {
        return get(dst, 0, dst.size)
    }

    /**
     * The Function is put
     *
     * @param src of RpcByteBuffer
     *
     * @return Type of RpcByteBuffer
     * @since 0.32.5
     */
    public func put(src: RpcByteBuffer) : RpcByteBuffer

    /**
     * The Function is put
     *
     * @param src of Array<UInt8>
     * @param offset of Int64
     * @param length of Int64
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public func put(src: Array<UInt8>, offset:Int64, length: Int64): RpcByteBuffer

    /**
     * The Function is put
     *
     * @param src of Array<UInt8>
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public open func put(src: Array<UInt8>): RpcByteBuffer {
        return this.put(src, 0, src.size)
    }

    /**
     * The Function is hasArray
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public open func hasArray(): Bool {
        return false
    }

    // override
    /**
     * The Function is array
     *
     * @return Type of Array<UInt8>
     * @since 0.32.5
     */
    public override func array(): Array<UInt8> {
        return this.hb
    }

    /**
     * The Function is arrayOffset
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public override func arrayOffset(): Int64 {
        return this.offset
    }

    /**
     * The Function is position
     *
     * @param newPosition of Int64
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public override func position(newPosition: Int64): RpcByteBuffer {
        super.position(newPosition)
        return this
    }

    /**
     * The Function is limit
     *
     * @param newLimit of Int64
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public override func limit(newLimit: Int64): RpcByteBuffer {
        super.limit(newLimit)
        return this
    }

    /**
     * The Function is reset
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public override func reset(): RpcByteBuffer {
        super.reset()
        return this
    }


    /**
     * The Function is clear
     *
     * @since 0.32.5
     */
    public override func clear () {
        super.clear()
        return this
    }

    /**
     * The Function is flip
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public override func flip(): RpcByteBuffer {
        super.flip()
        return this
    }

    /**
     * The Function is rewind
     *
     * @return Type of Buffer
     * @since 0.32.5
     */
    public override func rewind(): RpcByteBuffer {
        super.rewind()
        return this
    }

    /**
     * The Function is compact
     *
     * @return Type of RpcByteBuffer
     * @since 0.32.5
     */
    public func compact(): RpcByteBuffer

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.32.5
     */
    public open func toString(): String {
        let sb = StringBuilder()
        sb.append("RpcByteBuffer: [offset=")
        sb.append(this.offset)
        sb.append(" mark=")
        sb.append(this.mar)
        sb.append(" pos=")
        sb.append(position())
        sb.append(" lim=")
        sb.append(limit())
        sb.append(" cap=")
        sb.append(capacity())
        sb.append("]")
        let src = sb.toString()
        sb.reset()
        return src
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    @OverflowWrapping
    public open func hashCode(): Int64 {
        var h: Int32 = 1
        var p = position()
        for (i in limit()-1..=p:-1) {
            h = 31 * h + Int32(get(i))
        }
        return Int64(h)
    }

    /**
     * The Function is ==
     *
     * @param that of Buffer
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public open operator func == (that: Buffer): Bool {
        return refEq(this, that)
    }
    /**
     * The Function is !=
     *
     * @param that of Buffer
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public open operator func != (that: Buffer): Bool {
        return !refEq(this, that)
    }

    /**
     * The Function is slice
     *
     * @param pos of Int64
     * @param lim of Int64
     *
     * @return Type of RpcByteBuffer
     * @since 0.32.5
     */
    public func slice(pos: Int64, lim: Int64): RpcByteBuffer
    
}
