/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
 
/**
 * @file
 * The file declars the Proto class.
 */
package rpc4cj.util

internal import protobuf.*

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
     * @return Type of Array<Byte>
     */
    public static func marshal(m: MessageLite): Array<Byte> {
        return m.pack()
    }

    public static func unmarshal(b: ArrayList<Byte>, m: MessageLite): Unit {
        m.unpack(b)
    }
}