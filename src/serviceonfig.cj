package grpc

from std import time.Duration


public class MethodConfig {
    protected var WaitForReady: Bool = false
    protected var Timeout: Duration = Duration.nanosecond(0)
    protected var MaxReqSize: Int64 = 0
    protected var MaxRespSize: Int64 = 0
    protected var RetryPolicy: RetryPolicy = RetryPolicy()
}

public class RetryPolicy {
    protected var MaxAttempts: Int64 = 0
    protected var InitialBackoff: Duration = Duration.nanosecond(0)
    protected var MaxBackoff: Duration = Duration.nanosecond(0)
    protected var BackoffMultiplier: Float64 = 0.0
    protected var RetryableStatusCodes: HashMap<UInt32, Bool> = HashMap<UInt32, Bool>()
}

public class ServiceConfig {
    protected var LB: String = ""
    private var lbConfig: String = ""
    protected var Methods: HashMap<String,MethodConfig> = HashMap<String,MethodConfig>()
    protected var retryThrottling: RetryThrottlingPolicy = RetryThrottlingPolicy()
    protected var healthCheckConfig: HealthCheckConfig = HealthCheckConfig()
    protected var rawJSONString: String = ""
}

public class RetryThrottlingPolicy {
    protected var maxTokens: Float64 = 0.0
    protected var tokenRatio: Float64 = 0.0
}

public class HealthCheckConfig {
    protected var ServiceName: String = ""
}
