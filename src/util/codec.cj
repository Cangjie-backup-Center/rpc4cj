/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the BaseCodec class.
 */
package util

from std import collection.*
from protobuf import protobuf.*

/**
 * The class is BaseCodec
 * @author chenshushen
 * @since 0.30.4
 */
public class BaseCodec {
    /**
     * The Function is marshal
     *
     * @param m of Any
     *
     * @return Type of ArrayList<Byte>
     */
    public func marshal(m: MessageLite): ArrayList<Byte> {
        if (m is MessageLite){
            return Proto.marshal((m as MessageLite).getOrThrow())
        } else {
            throw Exception("failed to marshal, message is not proto Message")
        }
        return ArrayList<Byte>()
    }

    public func unmarshal(data: ArrayList<Byte>, m: Any): Unit {
        if (m is MessageLite){
            Proto.unmarshal(data, (m as MessageLite).getOrThrow())
        } else {
            throw Exception("failed to unmarshal, message is not proto Message")
        }
        return ()
    }
}