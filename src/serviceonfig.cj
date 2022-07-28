/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the MethodConfig and ServiceConfig class.
 */
package grpc

from std import time.Duration


/**
 * The class is MethodConfig
 * @author chenshushen
 * @since 0.30.4
 */
public class MethodConfig {
    /* var member WaitForReady type is Bool */
    protected var WaitForReady: Bool = false
    /* var member Timeout type is Duration */
    protected var Timeout: Duration = Duration.nanosecond(0)
    /* var member MaxReqSize type is Int64 */
    protected var MaxReqSize: Int64 = 0
    /* var member MaxRespSize type is Int64 */
    protected var MaxRespSize: Int64 = 0
    /* var member RetryPolicy type is RetryPolicy */
    protected var RetryPolicy: RetryPolicy = RetryPolicy()
}

/**
 * The class is RetryPolicy
 * @author chenshushen
 * @since 0.30.4
 */
public class RetryPolicy {
    /* var member MaxAttempts type is Int64 */
    protected var MaxAttempts: Int64 = 0
    /* var member InitialBackoff type is Duration */
    protected var InitialBackoff: Duration = Duration.nanosecond(0)
    /* var member MaxBackoff type is Duration */
    protected var MaxBackoff: Duration = Duration.nanosecond(0)
    /* var member BackoffMultiplier type is Float64 */
    protected var BackoffMultiplier: Float64 = 0.0
    /* var member RetryableStatusCodes type is HashMap<UInt32, Bool> */
    protected var RetryableStatusCodes: HashMap<UInt32, Bool> = HashMap<UInt32, Bool>()
}

/**
 * The class is ServiceConfig
 * @author chenshushen
 * @since 0.30.4
 */
public class ServiceConfig {
    /* var member LB type is String */
    protected var LB: String = ""
    /* var member lbConfig type is String */
    private var lbConfig: String = ""
    /* var member Methods type is HashMap<String,MethodConfig> */
    protected var Methods: HashMap<String,MethodConfig> = HashMap<String,MethodConfig>()
    /* var member retryThrottling type is RetryThrottlingPolicy */
    protected var retryThrottling: RetryThrottlingPolicy = RetryThrottlingPolicy()
    /* var member healthCheckConfig type is HealthCheckConfig */
    protected var healthCheckConfig: HealthCheckConfig = HealthCheckConfig()
    /* var member rawJSONString type is String */
    protected var rawJSONString: String = ""
}

/**
 * The class is RetryThrottlingPolicy
 * @author chenshushen
 * @since 0.30.4
 */
public class RetryThrottlingPolicy {
    /* var member maxTokens type is Float64 */
    protected var maxTokens: Float64 = 0.0
    /* var member tokenRatio type is Float64 */
    protected var tokenRatio: Float64 = 0.0
}

/**
 * The class is HealthCheckConfig
 * @author chenshushen
 * @since 0.30.4
 */
public class HealthCheckConfig {
    /* var member ServiceName type is String */
    protected var ServiceName: String = ""
}
