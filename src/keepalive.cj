/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the ClientParameters class.
 */
package grpc

from std import time.Duration

/*
 * The class is ClientParameters
 * @author chenshushen
 * @since 0.30.4
 */
class ClientParameters {
    /* var member Time type is Duration */
    protected var Time: Duration = Duration.nanosecond(0)
    /* var member Timeout type is Duration */
    protected var Timeout: Duration = Duration.nanosecond(0)
    /* var member PermitWithoutStream type is Bool */
    protected var PermitWithoutStream: Bool = false
}