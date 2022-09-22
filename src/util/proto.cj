/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */
 
/**
 * @file
 * The file declars the Proto class.
 */
package util

from protobuf import protobuf.*
from std import collection.*

/*
 * The class is Proto
 * @author chenshushen
 * @since 0.30.4
 */
class Proto {
    /**
     * The Function is marshal
     *
     * @param m of MessageLite
     *
     * @return Type of ArrayList<Byte>
     */
    public static func marshal(m: MessageLite): ArrayList<Byte> {
        var q = ArrayList<Byte>()
        m.pack(q)
        return q
    }

    public static func unmarshal(b: ArrayList<Byte>, m: MessageLite): Unit {
        // decode
        m.unpack(b)
        //m.fromBytes(b)
    }
}