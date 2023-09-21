/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the ItemList class.
 */

package buffer

/*
 * The class is ItemNode<T>
 * @author @chinesebear
 * @since 0.28.4
 */
public class ItemNode<T> {
    ItemNode(public var prev!: ?ItemNode<T>, public var value!: T, public var next!: ?ItemNode<T>) {}
}

/**
 * This class LinkList is link list data structure
 * @author @chinesebear
 * @since 0.28.4
 */
public class ItemList<T> <: Collection<T> {
    private var mySize: Int64 = 0
    private var first: ?ItemNode<T> = None
    private var last: ?ItemNode<T> = None

    private var notEmpty: ConditionID
    private let m: MultiConditionMonitor = MultiConditionMonitor()

    /**
     * The Function is init constructor
     *
     *
     * @since 0.28.4
     */
    public init() {
        synchronized(m) {
            this.notEmpty = m.newCondition()
        }
    }

    /**
     * ItemList size
     *
     * @return Int64 Return size value
     * @since 0.28.4
     */
    public prop size: Int64 {
        get() {
            synchronized(m) {
                return mySize
            }
        }
    }

    /**
     * The Function is clear
     *
     *
     * @return Type of Unit
     */
    public func clear(): Unit {
        synchronized(m) {
            mySize = 0
            first = None
            last = None
        }
    }

    public func dequeueAll(): ?ItemNode<T> {
        synchronized(m) {
            this.mySize = 0
            let h: ?ItemNode<T> = this.first
            this.first = None
            this.last = None
            return h
        }
    }

    /**
     * Judge ItemList whether it is empty
     *
     * @return Bool The return type of Bool
     * @since 0.28.4
     */
    public func isEmpty(): Bool {
        synchronized(m) {
            return this.mySize == 0
        }
    }

    /**
     * ItemList iterator
     *
     * @return Iterator The return type of Iterator<T>
     * @since 0.28.4
     */
    public func iterator(): Iterator<T> {
        synchronized(m) {
            LinkedListIterator(this.first)
        }
    }

    /**
     * Get ItemList first value.
     *
     * @return T The return type of T
     * @since 0.28.4
     */
    public func getFirst(): T {
        synchronized(m) {
            if (size < 1) {
                m.wait(notEmpty)
            }
            match (this.first) {
                case Some(vul) => vul.value
                case _ => throw IndexOutOfBoundsException()
            }
        }
        // match (this.first) {
        //     case Some(vul) => vul.value
        //     case _ => throw IndexOutOfBoundsException()
        // }
    }

    public func peek(): T {
        synchronized(m) {
            return this.getFirst()
        }
        //return this.getFirst()
    }

    /**
     * Get ItemList last value.
     *
     * @return T The return type of T
     * @since 0.28.4
     */
    public func getLast(): T {
        synchronized(m) {
            if (size < 1) {
                m.wait(notEmpty)
            }
            match (this.last) {
                case Some(val) => val.value
                case _ => throw IndexOutOfBoundsException()
            }
        }
    }

    /**
     * Gets the value of the specified index
     *
     * @param indexNum ItemList index
     *
     * @return T Return value
     * @since 0.28.4
     */
    public func get(indexNum: Int64): T {
        synchronized(m) {
            if (indexNum < 0 || indexNum >= this.mySize) {
                throw IndexOutOfBoundsException()
            }
            match (at(indexNum)) {
                case Some(val) => val.value
                case _ => throw IndexOutOfBoundsException()
            }
        }
    }

    /**
     * Replace element at specified location
     *
     * @param index Specified location index
     * @param element Specified location value
     *
     * @return T The return type of T
     * @since 0.28.4
     */
    public func set(index: Int64, element: T): T {
        synchronized(m) {
            if (index < 0 || index >= this.mySize) {
                throw IndexOutOfBoundsException()
            }
            match (at(index)) {
                case Some(val) =>
                    let oldValue = val.value
                    val.value = element
                    oldValue
                case _ => throw IndexOutOfBoundsException()
            }
        }
    }

    /**
     * Append element before
     *
     * @param element Append element
     *
     * @since 0.28.4
     */
    public func prepend(element: T): Unit {
        synchronized(m) {
            this.linkFirst(element)
        }
    }

    /**
     * Append element after
     *
     * @param element Append element
     *
     * @since 0.28.4
     */
    public func append(element: T): Unit {
        synchronized(m) {
            m.notify(notEmpty)
            this.linkLast(element)
        }
    }

    public func enqueue(element: T): Unit {
        synchronized(m) {
            this.append(element)
        }
    }

    /**
     * Inserts an element at the specified location
     *
     * @param index Specified location index
     * @param element Insert element
     *
     * @since 0.28.4
     */
    public func insert(index: Int64, element: T): Unit {
        synchronized(m) {
            if (index < 0 || index > this.mySize) {
                throw IndexOutOfBoundsException()
            }
            if (index == 0) {
                this.linkFirst(element)
            } else {
                this.linkBefore(element, at(index))
            }
        }
    }

    /**
     * Removes the element at the specified location
     *
     * @param index Specified location index
     *
     * @return T The return type of T
     * @since 0.28.4
     */
    public func remove(index: Int64): T {
        synchronized(m) {
            if (index < 0 || index >= this.mySize) {
                throw IndexOutOfBoundsException()
            }
            match (at(index)) {
                case Some(val) => unlink(val)
                case _ => throw IndexOutOfBoundsException()
            }
        }
    }

    /**
     * Remove first element
     *
     * @return The return type of T
     * @since 0.28.4
     */
    public func removeFirst(): T {
        synchronized(m) {
            if (size < 1) {
                m.wait(notEmpty)
            }
            match (this.first) {
                case Some(val) => this.unlinkFirst(val)
                case _ => throw IndexOutOfBoundsException()
            }
        }
    }

    public func dequeue(): T {
        synchronized(m) {
            return this.removeFirst()
        }
    }

    /**
     * Remove last element
     *
     *
     * @return The return type of T
     * @since 0.28.4
     */
    public func removeLast(): T {
        synchronized(m) {
            match (this.last) {
                case Some(val) => unlinkLast(val)
                case _ => throw IndexOutOfBoundsException()
            }
        }
    }

    /*
     * The Function is at
     *
     * @param index of Int64
     *
     * @return Type of ?ItemNode<T>
     * @since 0.28.4
     */
    private func at(index: Int64): ?ItemNode<T> {
        synchronized(m) {
            if (index < (this.mySize >> 1)) {
                var x = this.first
                for (i in 0..index) {
                    match (x) {
                        case Some(val) => x = val.next
                        case _ => ()
                    }
                }
                x
            } else {
                var x = this.last
                var i = this.mySize - 1
                while (i > index) {
                    match (x) {
                        case Some(val) => x = val.prev
                        case _ => ()
                    }
                    i--
                }
                x
            }
        }
    }

    /*
     * The Function is linkFirst
     *
     * @param element of T
     *
     * @return Type of Unit
     * @since 0.28.4
     */
    private func linkFirst(element: T): Unit {
        synchronized(m) {
            let first = this.first
            let newNode = ItemNode(prev: None<ItemNode<T>>, value: element, next: first)
            this.first = newNode
            match (this.first) {
                case Some(val) => val.prev = newNode
                case _ => last = newNode
            }
            this.mySize++
        }
    }

    /*
     * The Function is linkLast
     *
     * @param element of T
     *
     * @return Type of Unit
     * @since 0.28.4
     */
    private func linkLast(element: T): Unit {
        synchronized(m) {
            let last = this.last
            let newNode = ItemNode(prev: last, value: element, next: None<ItemNode<T>>)
            this.last = newNode
            match (last) {
                case Some(val) => val.next = newNode
                case _ => first = newNode
            }
            this.mySize++
        }
    }

    /*
     * The Function is linkBefore
     *
     * @param element of T
     * @param succ of ?ItemNode<T>
     *
     * @return Type of Unit
     * @since 0.28.4
     */
    private func linkBefore(element: T, succ: ?ItemNode<T>): Unit {
        synchronized(m) {
            match (succ) {
                case Some(val) =>
                    let pred = val.prev
                    let newNode = ItemNode(prev: pred, value: element, next: succ)
                    val.prev = newNode
                    match (pred) {
                        case Some(v2) => v2.next = newNode
                        case _ => this.first = newNode
                    }
                    this.mySize++
                case _ => ()
            }
        }
    }

    /*
     * The Function is unlinkFirst
     *
     * @param x of ItemNode<T>
     *
     * @return Type of T
     * @since 0.28.4
     */
    private func unlinkFirst(x: ItemNode<T>): T {
        synchronized(m) {
            let element = x.value
            let next = x.next
            x.next = None
            this.first = next
            match (next) {
                case Some(val) => val.prev = None
                case _ => this.last = None
            }
            this.mySize--
            element
        }
    }

    /*
     * The Function is unlinkLast
     *
     * @param x of ItemNode<T>
     *
     * @return Type of T
     * @since 0.28.4
     */
    private func unlinkLast(x: ItemNode<T>): T {
        synchronized(m) {
            let element = x.value
            let prev = x.prev
            x.prev = None
            this.last = prev
            match (prev) {
                case Some(val) => val.next = None
                case _ => this.first = None
            }
            this.mySize--
            element
        }
    }

    /*
     * The Function is unlink
     *
     * @param x of ItemNode<T>
     *
     * @return Type of T
     * @since 0.28.4
     */
    private func unlink(x: ItemNode<T>): T {
        synchronized(m) {
            let element = x.value
            let next = x.next
            let prev = x.prev
            match (prev) {
                case Some(val) =>
                    val.next = next
                    x.prev = None
                case _ => this.first = next
            }
            match (next) {
                case Some(val) =>
                    val.prev = prev
                    x.next = None
                case _ => this.last = prev
            }
            this.mySize--
            element
        }
    }
}

/**
 * The class is ItemList Iterator
 * @author @chinesebear
 * @since 0.28.4
 */
public class LinkedListIterator<T> <: Iterator<T> {
    LinkedListIterator(var current: ?ItemNode<T>) {}

    /**
     * The Function is next
     *
     *
     * @return Type of ?T
     * @since 0.28.4
     */
    public func next(): ?T {
        match (current) {
            case Some(val) =>
                let element = val.value
                current = val.next
                element
            case _ => None
        }
    }

    /**
     * The Function is iterator
     *
     *
     * @return Type of Iterator<T>
     * @since 0.28.4
     */
    public func iterator(): Iterator<T> {
        return this
    }
}
