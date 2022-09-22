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

    /**
     * The Function is init constructor
     *
     *
     * @since 0.28.4
     */
    public init() {}

    /**
     * ItemList size
     *
     * @return Int64 Return size value
     * @since 0.28.4
     */
    public prop let size: Int64 {
        get(){return mySize}
    }


    /**
     * The Function is clear
     *
     *
     * @return Type of Unit
     */
    public func clear(): Unit {
        mySize = 0
        first = None
        last = None
    }

    public func dequeueAll(): ?ItemNode<T> {
        mySize = 0
        let h: ?ItemNode<T> = first
        first = None
        last = None
        return h
    }

    /**
     * Judge ItemList whether it is empty
     *
     * @return Bool The return type of Bool
     * @since 0.28.4
     */
    public func isEmpty(): Bool {
        mySize == 0
    }

    /**
     * ItemList iterator
     *
     * @return Iterator The return type of Iterator<T>
     * @since 0.28.4
     */
    public func iterator(): Iterator<T> {
        LinkedListIterator(first)
    }

    /**
     * Get ItemList first value.
     *
     * @return T The return type of T
     * @since 0.28.4
     */
    public func getFirst(): T {
        match (first) {
            case Some(v) => v.value
            case _ => throw IndexOutOfBoundsException()
        }
    }

    public func peek(): T {
        return this.getFirst()
    }

    /**
     * Get ItemList last value.
     *
     * @return T The return type of T
     * @since 0.28.4
     */
    public func getLast(): T {
        match (last) {
            case Some(v) => v.value
            case _ => throw IndexOutOfBoundsException()
        }
    }

    /**
     * Gets the value of the specified index
     *
     * @param index ItemList index
     *
     * @return T Return value
     * @since 0.28.4
     */
    public func get(index: Int64): T {
        if (index < 0 || index >= mySize) {
            throw IndexOutOfBoundsException()
        }
        match (at(index)) {
            case Some(v) => v.value
            case _ => throw IndexOutOfBoundsException()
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
        if (index < 0 || index >= mySize) {
            throw IndexOutOfBoundsException()
        }
        match (at(index)) {
            case Some(v) =>
                let oldValue = v.value
                v.value = element
                oldValue
            case _ => throw IndexOutOfBoundsException()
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
        linkFirst(element)
    }

    /**
     * Append element after
     *
     * @param element Append element
     *
     * @since 0.28.4
     */
    public func append(element: T): Unit {
        linkLast(element)
    }

    public func enqueue(element: T): Unit {
        this.append(element)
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
        if (index < 0 || index > mySize) {
            throw IndexOutOfBoundsException()
        }
        if (index == 0) {
            linkFirst(element)
        } else {
            linkBefore(element, at(index))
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
        if (index < 0 || index >= mySize) {
            throw IndexOutOfBoundsException()
        }
        match (at(index)) {
            case Some(v) => unlink(v)
            case _ => throw IndexOutOfBoundsException()
        }
    }

    /**
     * Remove first element
     *
     * @return The return type of T
     * @since 0.28.4
     */
    public func removeFirst(): T {
        match (first) {
            case Some(v) => unlinkFirst(v)
            case _ => throw IndexOutOfBoundsException()
        }
    }

    public func dequeue(): T {
        return this.removeFirst()
    }

    /**
     * Remove last element
     *
     *
     * @return The return type of T
     * @since 0.28.4
     */
    public func removeLast(): T {
        match (last) {
            case Some(v) => unlinkLast(v)
            case _ => throw IndexOutOfBoundsException()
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
        if (index < (mySize >> 1)) {
            var x = first
            for (i in 0..index) {
                match (x) {
                    case Some(v) => x = v.next
                    case _ => ()
                }
            }
            x
        } else {
            var x = last
            var i = mySize - 1
            while (i > index) {
                match (x) {
                    case Some(v) => x = v.prev
                    case _ => ()
                }
                i--
            }
            x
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
        let first = this.first
        let newNode = ItemNode(prev: None<ItemNode<T>>, value: element, next: first)
        this.first = newNode
        match (first) {
            case Some(v) => v.prev = newNode
            case _ => last = newNode
        }
        mySize++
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
        let last = this.last
        let newNode = ItemNode(prev: last, value: element, next: None<ItemNode<T>>)
        this.last = newNode
        match (last) {
            case Some(v) => v.next = newNode
            case _ => first = newNode
        }
        mySize++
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
        match (succ) {
            case Some(v) =>
                let pred = v.prev
                let newNode = ItemNode(prev: pred, value: element, next: succ)
                v.prev = newNode
                match (pred) {
                    case Some(v2) => v2.next = newNode
                    case _ => first = newNode
                }
                mySize++
            case _ => ()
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
        let element = x.value
        let next = x.next
        x.next = None
        this.first = next
        match (next) {
            case Some(v) => v.prev = None
            case _ => last = None
        }
        mySize--
        element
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
        let element = x.value
        let prev = x.prev
        x.prev = None
        this.last = prev
        match (prev) {
            case Some(v) => v.next = None
            case _ => first = None
        }
        mySize--
        element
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
        let element = x.value
        let next = x.next
        let prev = x.prev
        match (prev) {
            case Some(v) =>
                v.next = next
                x.prev = None
            case _ =>
                first = next
        }
        match (next) {
            case Some(v) =>
                v.prev = prev
                x.next = None
            case _ =>
                last = prev
        }
        mySize--
        element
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
            case Some(v) =>
                let element = v.value
                current = v.next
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
        this
    }
}
