package grpc

public enum ConState {
    |IDLE
    |CONNECTING
    |READY
    |TRANSIENT_FAILURE
    |SHUTDOWN
    |INVALID_STATE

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

    public operator func != (that: ConState): Bool {
        return !(this == that)
    }
}