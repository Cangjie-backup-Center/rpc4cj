/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */
 
/**
 * @file
 * The file declars the Proto class.
 */
package util

from protobuf import protobuf.*

/*
 * The class is Proto
 * @author chenshushen
 * @since 0.30.4
 */
class Proto {
    /**
     * The Function is marshal
     *
     * @param m of Message
     *
     * @return Type of ArrayList<Byte>
     */
    public static func marshal(m: Message): Array<Byte> {
        return m.pack()
    }

    public static func unmarshal(b: ArrayList<Byte>, m: Message): Unit {
        m.unpack(b)
    }
}