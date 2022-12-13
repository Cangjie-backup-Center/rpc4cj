/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */


/**
 * @file The file declars the BlockQueue class.
 */

package buffer

from std import sync.*

/**
 * The class is BlockByteQueue
 * @since
 */
public class BlockByteQueue {
    private static let defaultCapacity: Int64 = 1024

    private var myData: Array<UInt8>
    private var start: Int64
    private var length_: Int64

    private let m: MultiConditionMonitor = MultiConditionMonitor()
    private var notEmpty: ConditionID

    public init(size: Int64) {
        this.myData = Array<UInt8>(size, item: 0)
        this.start = 0
        this.length_ = 0
        synchronized(m) {
            this.notEmpty = m.newCondition()
        }
    }

    public prop let length: Int64 {
        get(){return this.length_}
    }

    public prop let dataSize: Int64 {
        get(){return this.myData.size}
    }

    public func appendAll(buf: Array<UInt8>): Unit {
        synchronized(m) {
            let bufSize: Int64 = buf.size
            if (bufSize == 0) {
                return
            }
            this.reserve(bufSize)
            buf.copyTo(this.myData, 0, this.start + this.length_, bufSize)
            m.notify(notEmpty)
            this.length_ += bufSize
        }
    }

    func reserve(needCapacity: Int64): Unit {
        if (this.myData.size - this.start - this.length_ >= needCapacity){
            return
        }
        this.grow(this.myData.size + needCapacity)
    }

    private func grow(minCapacity: Int64): Unit {
        let oldCapacity: Int64 = this.myData.size
        var newCapacity: Int64 = oldCapacity + (oldCapacity >> 1)
        if (newCapacity < minCapacity) {
            newCapacity = minCapacity
        }
        let newData: Array<UInt8> = Array<UInt8>(newCapacity, item: 0)

        this.myData.copyTo(newData, 0, 0, this.start + this.length_)
        this.myData = newData
    }

    public func get(buf: Array<UInt8>): Int64 {
        synchronized(m) {
            let size: Int64 = buf.size
            while (this.length_ < size) {
                m.wait(notEmpty)
            }
            this.myData.copyTo(buf, this.start, 0, size)
            if (this.length_ > size) {
                this.length_ -= size
                this.start += size
            } else {
                this.start = 0
                this.length_ = 0
            }
            return size
        }
    }

    public func getAll(): Array<UInt8> {
        let buf: Array<UInt8> = Array<UInt8>(this.length_, item: 0)
        this.myData.copyTo(buf, this.start, 0, this.length_)
        this.start = 0
        this.length_ = 0
        return buf
    }

    public func clear() {
        synchronized(m) {
            this.start = 0
            this.length_ = 0
        }
    }
}
