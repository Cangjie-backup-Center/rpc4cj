/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the LinkedList class.
 */

package http2.buffer

public class Node<T> {
    Node(var prev!: ?Node<T>, var value!: T, var next!: ?Node<T>) {}
}

public class LinkedList<T> <: Collection<T> {
    private var mySize: Int64 = 0
    private var first: ?Node<T> = None
    private var last: ?Node<T> = None

    public init() {}

    public prop let size: Int64 {
        get() {
            return this.mySize
        }
    }
    public func clear(): Unit {
        this.mySize = 0
        this.first = None
        this.last = None
    }

    public func isEmpty(): Bool {
        this.mySize == 0
    }

    public func iterator(): Iterator<T> {
        LinkedListIterator(this.first)
    }

    public func getFirst(): T {
        return match (this.first) {
            case Some(v) => v.value
            case _ => throw IndexOutOfBoundsException()
        }
    }

    public func getLast(): T {
        return match (this.last) {
            case Some(v) => v.value
            case _ => throw IndexOutOfBoundsException()
        }
    }

    public func get(index: Int64): T {
        if (index < 0 || index >= this.mySize) {
            throw IndexOutOfBoundsException()
        }
        match (at(index)) {
            case Some(v) => v.value
            case _ => throw IndexOutOfBoundsException()
        }
    }

    public func set(index: Int64, element: T): T {
        if (index < 0 || index >= this.mySize) {
            throw IndexOutOfBoundsException()
        }
        match (at(index)) {
            case Some(v) =>
                let oldValue = v.value
                v.value = element
                return oldValue
            case _ => throw IndexOutOfBoundsException()
        }
    }

    @fastCall
    public func prepend(element: T): Unit {
        this.linkFirst(element)
    }

    @fastCall
    public func append(element: T): Unit {
        this.linkLast(element)
    }

    public func appendAll(elements: Collection<T>): Unit {
        for (element in elements) {
            this.linkLast(element)
        }
    }

    public func insert(index: Int64, element: T): Unit {
        if (index < 0 || index > this.mySize) {
            throw IndexOutOfBoundsException()
        }
        if (index == 0) {
            this.linkFirst(element)
        } else if (index == this.mySize - 1) {
            this.linkLast(element)
        } else {
            this.linkBefore(element, at(index))
        }
    }

    public func remove(index: Int64): T {
        if (index < 0 || index >= this.mySize) {
            throw IndexOutOfBoundsException()
        }
        match (at(index)) {
            case Some(v) => this.unlink(v)
            case _ => throw IndexOutOfBoundsException()
        }
    }

    public func removeFirst(): T {
        match (first) {
            case Some(v) => this.unlinkFirst(v)
            case _ => throw IndexOutOfBoundsException()
        }
    }

    public func removeLast(): T {
        match (last) {
            case Some(v) => this.unlinkLast(v)
            case _ => throw IndexOutOfBoundsException()
        }
    }

    private func at(index: Int64): ?Node<T> {
        if (index < (this.mySize >> 1)) {
            var x: ?Node<T> = first
            for (i in 0..index) {
                match (x) {
                    case Some(v) => x = v.next
                    case _ => ()
                }
            }
            x
        } else {
            var x = last
            var i = this.mySize - 1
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

    private func linkFirst(element: T): Unit {
        let first = this.first
        let newNode = Node(prev: None<Node<T>>, value: element, next: first)
        this.first = newNode
        match (first) {
            case Some(v) => v.prev = newNode
            case _ => last = newNode
        }
        this.mySize++
    }

    private func linkLast(element: T): Unit {
        let last = this.last
        let newNode = Node(prev: last, value: element, next: None<Node<T>>)
        this.last = newNode
        match (last) {
            case Some(v) => v.next = newNode
            case _ => first = newNode
        }
        this.mySize++
    }

    private func linkBefore(element: T, succ: ?Node<T>): Unit {
        match (succ) {
            case Some(v) =>
                let pred = v.prev
                let newNode = Node(prev: pred, value: element, next: succ)
                v.prev = newNode
                match (pred) {
                    case Some(v2) => v2.next = newNode
                    case _ => first = newNode
                }
                this.mySize++
            case _ => ()
        }
    }

    private func unlinkFirst(x: Node<T>): T {
        let element = x.value
        let next = x.next
        x.next = None
        this.first = next
        match (next) {
            case Some(v) => v.prev = None
            case _ => last = None
        }
        this.mySize--
        element
    }

    private func unlinkLast(x: Node<T>): T {
        let elements = x.value
        let prev = x.prev
        x.prev = None
        this.last = prev
        match (prev) {
            case Some(v) => v.next = None
            case _ => first = None
        }
        this.mySize--
        elements
    }

    private func unlink(x: Node<T>): T {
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
        this.mySize--
        element
    }
}

public class LinkedListIterator<T> <: Iterator<T> {
    LinkedListIterator(var current: ?Node<T>) {}

    public func next(): ?T {
        match (current) {
            case Some(v) =>
                let element = v.value
                current = v.next
                element
            case _ => None
        }
    }

    public func iterator(): Iterator<T> {
        this
    }
}
