/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file The file declars the xxx class.
 */

package rpc4cj.http2.buffer

/**
 * The class is SyncMap<K, inherited from Hashable & Equatable<K>
 * @since
 */
public class SyncMap<K, V> <: Map<K, V> where K <: Hashable & Equatable<K> {
    private let lock = ReentrantMutex()
    private let map: HashMap<K, V>

    /**
     * The Function is init constructor
     *
     * @since
     */
    public init(){
        synchronized(lock) {
            this.map = HashMap<K, V>()
        }
    }
    public init(elements: Array<(K,V)>){
        synchronized(lock) {
            this.map  = HashMap<K, V>(elements)
        }
    }
    public init(capacity: Int64){
        synchronized(lock) {
            this.map  = HashMap<K, V>(capacity)
        }
    }
    public init(size: Int64, initElement: (Int64) -> (K, V)){
        synchronized(lock) {
            this.map  = HashMap<K, V>(size, initElement)
        }
    }

    /**
     * The Function is put
     *
     * @param The param is key of K
     * @param The param is value of V
     *
     * @return The return type of Option<V>
     * @since
     */
    public func add(key: K, value: V): Option<V>{
        synchronized(lock) {
            return this.map.add(key, value)
        }
    }

    /**
     * The Function is get
     *
     * @param The param is key of K
     *
     * @return The return type of Option<V>
     * @since
     */
    public func get(key: K): Option<V>{
        synchronized(lock) {
            return this.map.get(key)
        }
    }

    public func contains(key: K): Bool{
        synchronized(lock) {
            return this.map.contains(key)
        }
    }
    public func contains(all!: Collection<K>): Bool{
        synchronized(lock) {
            return this.map.contains(all: all)
        }
    }

    public func add(all!: Collection<(K, V)>): Unit{
        synchronized(lock) {
            this.map.add(all: all)
        }
    }
    public func remove(key: K): Option<V>{
        synchronized(lock) {
            return this.map.remove(key)
        }
    }
    public func remove(all!: Collection<K>): Unit{
        synchronized(lock) {
            this.map.remove(all: all)
        }
    }
    public func removeIf(predicate: (K, V) -> Bool): Unit{
        synchronized(lock) {
            return this.map.removeIf(predicate)
        }
    }
    public func clear(): Unit{
        synchronized(lock) {
            return this.map.clear()
        }
    }
    public func reserve(additional: Int64): Unit{
        synchronized(lock) {
            return this.map.reserve(additional)
        }
    }
    public func capacity(): Int64{
        synchronized(lock) {
            return this.map.capacity
        }
    }
    public func clone(): HashMap<K, V>{
        synchronized(lock) {
            return this.map.clone()
        }
    }
    public func keys(): EquatableCollection<K>{
        synchronized(lock) {
            return this.map.keys()
        }
    }
    public func values(): Collection<V>{
        synchronized(lock) {
            return this.map.values()
        }
    }
    public func iterator(): HashMapIterator<K, V>{
        synchronized(lock) {
            return HashMap<K,V>(this.map).iterator()
        }
    }
    public prop size: Int64 {
        get () {
            synchronized(lock) {
                return this.map.size
            }
        }
    }
    public func isEmpty(): Bool{
        synchronized(lock) {
            return this.map.isEmpty()
        }
    }
    public operator func [](key: K, value!: V): Unit{
        synchronized(lock) {
            this.map.add(key,value)
        }
    }
    public operator func [](key: K): V{
        synchronized(lock) {
            return this.map[key]
        }
    }
    
    public func entryView(key: K): MapEntryView<K, V> {
        synchronized(lock) {
            return this.map.entryView(key)
        }
    }
}