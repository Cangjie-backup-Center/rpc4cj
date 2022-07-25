/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import collection.*
from protobuf import protobuf.*

/*
 * The class is BaseCodec
 * @author chenshushen
 * @since 0.29.3
 */
public class BaseCodec {
    /**
     * The Function is marshal
     *
     * @param m of Any
     *
     * @return Type of ArrayList<Byte>
     * @since 0.29.3
     */
    public func marshal(m: Any): ArrayList<Byte> {
        if (m is MessageLite){
            return Proto.marshal((m as MessageLite).getOrThrow())
        } else {
            throw Exception("failed to marshal, message is not proto Message")
        }
        return ArrayList<Byte>()
    }
}