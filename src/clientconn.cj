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
    private var target: String = ""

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
    public func invoke(method: String, input: Any): Any {
        var cs = ClientStream(this, method, StreamDesc(false,false))
        cs.sendMsg(input)
        return cs.recvMsg()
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