/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import collection.*

/**
 * The class is ClientConn
 * @author chenshushen
 * @since 0.29.3
 */
public class ClientConn {
    public var target: String = ""

    init(target: String) {
        this.target = target
    }

    init() {}

    /**
     * The Function is invoke
     *
     * @param method of String
     * @param input of Any
     *
     * @return Type of Any
     * @since 0.29.3
     */
    public func invoke(method: String, input: Any, output: Any): Any {
        var cs = ClientStream(this, method, StreamDesc(false,false))
        var result: ArrayList<UInt8> = cs.sendMsg(input)
        return cs.recvMsg(output, result)
    }
}

/**
 * The Function is dial
 *
 * @param target of String
 *
 * @return Type of ClientConn
 * @since 0.29.3
 */
public func dial(target: String): ClientConn {
    return dialContext(target)
}

func dialContext(target: String): ClientConn {
    var cc: ClientConn= ClientConn(target)
    return cc
}