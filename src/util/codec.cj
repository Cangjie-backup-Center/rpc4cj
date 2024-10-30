/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the BaseCodec class.
 */
package rpc4cj.util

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
     * @return Type of Array<Byte>
     */
    public func marshal(m: MessageLite): Array<Byte> {
        return Proto.marshal(m)
    }

    public func unmarshal(data: ArrayList<Byte>, m: MessageLite): Unit {
        Proto.unmarshal(data, m)
    }
}