/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the ClientParameters class, class ServerParameters, class EnforcementPolicy.
 */
package rpc4cj.util


/*
 * The class is ClientParameters
 * @author chenshushen
 * @since 0.30.4
 */
public class ClientParameters {
    /* var member Time type is Duration */
    public var Time: Duration = Duration.nanosecond*(0)
    /* var member Timeout type is Duration */
    public var Timeout: Duration = Duration.nanosecond*(0)
    /* var member PermitWithoutStream type is Bool */
    public var PermitWithoutStream: Bool = false
}

/**
 * ServerParameters is used to set the keepalive and max age parameters on the server side.
 * @author lipei
 * @since 0.32.5
 */
public class ServerParameters {

    /*
     * MaxConnectionIdle is a duration after which idle connections are closed by sending GoAway.
     * The idle duration is defined from the last time the number of outstanding RPCs becomes zero or a connection is established.
     * The current default is infinity.
     */
    public var maxConnectionIdle: Duration = EMPTY_TIME

    /*
     * Is the maximum time that a connection may exist before it is closed by sending GoAway.
     * MaxConnectionAge will increase random jitter by+/- 10% to disperse connection storms.
     * The current default is infinity.
     */
    public var maxConnectionAge: Duration = EMPTY_TIME

    /*
     * It is an addition period after MaxConnectionAge.
     * After this period, the connection will be forced to close.
     * The current default is infinity.
     */
    public var maxConnectionAgeGrace: Duration = EMPTY_TIME

    /*
     * After a period of time, if the server does not see any activity, it will ping the client to see if the transmission is still valid.
     * If it is set to less than 1s, the minimum value of 1s will be used.
     * The current default is 2 hours.
     */
    public var time: Duration = Duration.hour*(2)

    /*
     * After pinging for keepalive check, the server will wait for a timeout period.
     * If no activity is seen after that, the connection will be closed.
     * The current default is 20 seconds.
     */
    public var timeout: Duration = Duration.second*(20)

    /**
     * The Function is init constructor
     *
     * @param maxConnectionIdle of Duration, and the Default value is EMPTY_TIME
     * @param maxConnectionAge of Duration, and the Default value is EMPTY_TIME
     * @param maxConnectionAgeGrace of Duration, and the Default value is EMPTY_TIME
     * @param time of Duration, and the Default value is Duration.hour(2)
     * @param timeout of Duration, and the Default value is Duration.second(20)
     * @since 0.32.5
     */
    public init(maxConnectionIdle!: Duration = EMPTY_TIME,
                maxConnectionAge!: Duration = EMPTY_TIME,
                maxConnectionAgeGrace!: Duration = EMPTY_TIME,
                time!: Duration = Duration.hour*(2),
                timeout!: Duration = Duration.second*(20)) {
        this.maxConnectionIdle = maxConnectionIdle
        this.maxConnectionAge = maxConnectionAge
        this.maxConnectionAgeGrace = maxConnectionAgeGrace
        this.time = time
        this.timeout = timeout
    }
}

/**
 * It is used to set the keepalive enforcement policy on the server side.
 * The server will close connections to clients that violate this policy.
 * @author lipei
 * @since 0.32.5
 */
public class EnforcementPolicy {

    //It is the shortest time that the client should wait before sending a live ping. The current default is 5 minutes.
    public var minTime: Duration = Duration.minute*(5)

    /*
     * If true, the server allows active pings to be maintained even when there is no active flow (RPC).
     * If it is false, and the client sends a ping when there is no active stream, the server will send GOAWAY and close the connection.
     * The default is false.
     */
    public var permitWithoutStream: Bool = false

    /**
     * The Function is init constructor
     *
     * @param minTime of Duration, and the Default value is Duration.minute(5)
     * @param permitWithoutStream of Bool, and the Default value is false
     * @since 0.32.5
     */
    public init(minTime!: Duration = Duration.minute*(5), permitWithoutStream!: Bool = false) {
        this.minTime = minTime
        this.permitWithoutStream = permitWithoutStream
    }
}
