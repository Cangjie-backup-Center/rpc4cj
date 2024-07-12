/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package resolver

public class addressMapEntry { 
    public var addr:  Address = Address()
    public var value: String = ""

    public init (addr: Address, value: String) {
        this.addr = addr
        this.value = value
    }
}

/**
 * AddressMap is a map of addresses to arbitrary values taking into account
 * Attributes.  BalancerAttributes are ignored, as are Metadata and Type.
 * Multiple accesses may not be performed concurrently.  Must be created via
 * NewAddressMap; do not construct directly.
 */
public class AddressMap {
    var m: HashMap<String, addressMapEntryList> = HashMap<String, addressMapEntryList>()

    // Get returns the value for the address in the map, if present.
    public func get(addr: Address): (String, Bool) {
        var entryList = this.m[addr.addr]
        var entry = findAddressMapEntryList(entryList,addr)
        if (entry != -1) {
            return (entryList[entry].value, true)
        }
        throw NoneValueException()
    }


    // Set updates or adds the value to the address in the map.
    public func set(addr: Address, value: String): Unit {
        if(addr.addr.isEmpty()){
            throw Exception("Address addr is empty")
        }
        if (!m.contains(addr.addr)) {
            var val = addressMapEntryList()
            val.append(addressMapEntry(addr, value))
            m.put(addr.addr,val)
            // this.m[addr.addr][0].value = value
            // this.m[addr.addr][0].addr = addr
            return
        }
        var entryList = this.m[addr.addr]
        var entry = findAddressMapEntryList(entryList,addr)
        if (entry != -1) {
            this.m[addr.addr][entry].value = value
            return
        }
        var val = addressMapEntryList()
        val.append(addressMapEntry(addr, value))
        this.m.put(addr.addr, val)
    }

    // Delete removes addr from the map.
    public func delete(addr: Address): Unit {
        var entryList = this.m[addr.addr]
        var entry = findAddressMapEntryList(entryList,addr)
        if (entry == -1) {
            throw NoneValueException()
        }
        if (entryList.size == 1) {
            entryList = ArrayList<addressMapEntry>()
        } else {
            entryList.remove(entry)
        }
        this.m[addr.addr] = entryList
    }

    // Len returns the number of entries in the map.
    public func len(): Int64 {
        var ret = 0
        for ((_,v) in this.m) {
            ret += v.size
        }
        return ret 
    }

    // Keys returns a slice of all current map keys.
    public func keys(): ArrayList<Address> {
        var ret  = ArrayList<Address>(this.len())
        for ((_, entryList) in this.m) {
            for (entry in entryList) {
                ret.append(entry.addr)
            }
        }
        return ret
    }

}


type addressMapEntryList = ArrayList<addressMapEntry>

/**
 * NewAddressMap creates a new AddressMap.
 */
public func newAddressMap(): AddressMap {
    return AddressMap()
}

/**
 * find returns the index of addr in the addressMapEntry slice, or -1 if not
 * present.
 */
func findAddressMapEntryList(map: addressMapEntryList, addr: Address): Int64 {
    if (map.size == 0) {
        return -1
    }
    var i = 0
    for (v in map) {
        (v as addressMapEntry).getOrThrow().addr.serverName
        if (v.addr.serverName == addr.serverName &&
            v.addr.attributes.Equal(addr.attributes)){
            return i
        }
        i++
    }
    return -1
}
