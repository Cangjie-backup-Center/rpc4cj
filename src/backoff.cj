package grpc

from std import time.Duration
from std import random.*

public class BackoffConfig {
    public var maxDelay: Duration = Duration.nanosecond(0)
}

public class Config {
    public var baseDelay: Duration = Duration.nanosecond(0)
    public var multiplier: Float64 = 0.0
    public var jitter: Float64 = 0.0
    public var maxDelay: Duration = Duration.nanosecond(0)

    init(bd:Duration, mu: Float64, ji: Float64, md: Duration){
        baseDelay = bd
        multiplier = mu
        jitter = ji
        maxDelay = md
    }
}

public var DEFAULT_CONFIG = Config(Duration.second(1), 1.6, 0.2, Duration.second(120))

public interface Strategy {
    func Backoff(retries: Int64): Duration
}

public class Exponential <: Strategy {
    var config: Config = DEFAULT_CONFIG

    public init () {}
    public init (config: Config) {
        this.config = config
    }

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

