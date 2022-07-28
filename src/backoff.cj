/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the BackoffConfig class and Config class.
 */
package grpc

from std import time.Duration
from std import random.*

/**
 * The class is BackoffConfig
 * @author chenshushen
 * @since 0.30.4
 */
public class BackoffConfig {
    /** var member maxDelay type is Duration */
    public var maxDelay: Duration = Duration.nanosecond(0)
}

/**
 * The class is Config
 * @author chenshushen
 * @since 0.30.4
 */
public class Config {
    /** var member baseDelay type is Duration */
    public var baseDelay: Duration = Duration.nanosecond(0)
    /** var member multiplier type is Float64 */
    public var multiplier: Float64 = 0.0
    /** var member jitter type is Float64 */
    public var jitter: Float64 = 0.0
    /** var member maxDelay type is Duration */
    public var maxDelay: Duration = Duration.nanosecond(0)

    /*
     * The Function is init constructor
     *
     * @param bd of Duration
     * @param mu of Float64
     * @param ji of Float64
     * @param md of Duration
     */
    init(bd:Duration, mu: Float64, ji: Float64, md: Duration){
        baseDelay = bd
        multiplier = mu
        jitter = ji
        maxDelay = md
    }
}

/** var member DEFAULT_CONFIG */
public var DEFAULT_CONFIG = Config(Duration.second(1), 1.6, 0.2, Duration.second(120))

/**
 * The interface is Strategy
 * @author chenshushen
 * @since 0.30.4
 */
public interface Strategy {
    /*
     * The Function is Backoff
     *
     * @param retries of Int64
     *
     * @return Type of Duration
     */
    func Backoff(retries: Int64): Duration
}

/**
 * The class is Exponential inherited from Strategy
 * @author chenshushen
 * @since 0.30.4
 */
public class Exponential <: Strategy {
    /* var member config type is Config */
    var config: Config = DEFAULT_CONFIG

    /**
     * The Function is init constructor
     *
     */
    public init () {}
    /**
     * The Function is init constructor
     *
     * @param config of Config
     */
    public init (config: Config) {
        this.config = config
    }

    /**
     * The Function is Backoff
     *
     * @param retries of Int64
     *
     * @return Type of Duration
     */
    public func Backoff(retries: Int64): Duration {
        if (retries == 0) {
            return config.baseDelay
        }
        var parservalue = Float64(config.baseDelay.seconds())
        var backoff: Float64 = parservalue
        parservalue = Float64(config.maxDelay.seconds())
        var max: Float64 = parservalue
        var val = retries
        while (backoff < max && val > 0) {
            backoff *= config.multiplier
            val--
        }
        if (backoff > max) {
            backoff = max
        }
        var ramnum = Float64(randInt64())+Float64(randInt32())+Float64(randInt16()) + Float64(randUInt64())
        backoff *= 1.0 + config.jitter*(ramnum + randFloat64()*2.0-1.0)
        if (backoff < 0.0) {
            return Duration.nanosecond(0)
        }
        return Duration.second(retries)
    }
}

