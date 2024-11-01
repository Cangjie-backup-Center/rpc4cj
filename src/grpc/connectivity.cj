/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the ConState enum.
 */
package rpc4cj.grpc

public enum ConState {
    |IDLE
    |CONNECTING
    |READY
    |TRANSIENT_FAILURE
    |SHUTDOWN
    |INVALID_STATE

    /**
     * The Function is toString
     *
     * @return Type of String
     */
    public func toString(): String {
        return match(this) {
            case IDLE                => "IDLE"
            case CONNECTING          => "CONNECTING"
            case READY               => "READY"
            case TRANSIENT_FAILURE   => "TRANSIENT_FAILURE"
            case SHUTDOWN            => "SHUTDOWN"
            case INVALID_STATE       => "INVALID_STATE"
        }
    }

    /**
     * The Function is ==
     *
     * @param that of ConState
     *
     * @return Type of Bool
     */
    public operator func == (that: ConState): Bool {
        match ((this, that)) {
            case (IDLE, IDLE) => true
            case (CONNECTING, CONNECTING) => true
            case (READY, READY) => true
            case (TRANSIENT_FAILURE, TRANSIENT_FAILURE) => true
            case (SHUTDOWN, SHUTDOWN) => true
            case (INVALID_STATE, INVALID_STATE) => true
            case _ => false
        }
    }

    /**
     * The Function is !=
     *
     * @param that of ConState
     *
     * @return Type of Bool
     */
    public operator func != (that: ConState): Bool {
        return !(this == that)
    }
}