package grpc

from std import time.Duration

class ClientParameters {
    protected var Time: Duration = Duration.nanosecond(0)
    protected var Timeout: Duration = Duration.nanosecond(0)
    protected var PermitWithoutStream: Bool = false
}