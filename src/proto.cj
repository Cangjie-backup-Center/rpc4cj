/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */
 
/**
 * @file
 *
 */
package grpc

from protobuf import protobuf.*
from std import collection.*

/*
 * The class is Proto
 * @author chenshushen
 * @since 0.29.3
 */
class Proto {
    /**
     * The Function is marshal
     *
     * @param m of MessageLite
     *
     * @return Type of ArrayList<Byte>
     * @since 0.29.3
     */
    public static func marshal(m: MessageLite): ArrayList<Byte> {
        var q = ArrayList<Byte>()
        m.pack(q)
        return q
    }
}