/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the BaseCodec class.
 */
package util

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
    public func marshal(m: Message): Array<Byte> {
        return Proto.marshal(m)
    }

    public func unmarshal(data: ArrayList<Byte>, m: Message): Unit {
        Proto.unmarshal(data, m)
    }
}