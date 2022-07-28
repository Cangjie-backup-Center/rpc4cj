package grpc

public interface DialOption {
    func apply(da: DialOptions):Unit
}

public class DialOptions{
    var copts: ConnectOptions = ConnectOptions()
    var authority: String = ""
    var bs: Strategy = Exponential(DEFAULT_CONFIG)
    var callOptions: ArrayList<CallOption> = ArrayList<CallOption>()
}

public func newFuncDialOption(f: (DialOptions) -> Unit ): FuncDialOption {
    return FuncDialOption(f)
}

public func failOnNonTempDialError(bol: Bool): DialOption {
    return newFuncDialOption({dos: DialOptions => {
        dos.copts.failOnNonTempDialError = bol
    }})
}

public func withAuthority(str: String): DialOption {
    return newFuncDialOption({dos: DialOptions => {
        dos.authority = str
    }})
}

public func withBackoffConfig(b: BackoffConfig): DialOption {
    var bc = DEFAULT_CONFIG
    bc.maxDelay = b.maxDelay
    return withBackoff(Exponential(DEFAULT_CONFIG))
}

public func withBackoff(bs: Strategy): DialOption {
    return newFuncDialOption({dos: DialOptions => {
        dos.bs = bs
    }})
}

public func withReadBufferSize(s: Int64): DialOption {
    return newFuncDialOption({dos: DialOptions => {
        dos.copts.readBufferSize = s
    }})
}

public func withInitialWindowSize(s: Int32): DialOption {
    return newFuncDialOption({dos: DialOptions => {
        dos.copts.initialWindowSize = s
    }})
}

public func withInitialConnWindowSize(s: Int32): DialOption {
    return newFuncDialOption({dos: DialOptions => {
        dos.copts.initialConnWindowSize = s
    }})
}

public func withMaxMsgSize(s: Int64): DialOption {
    var arr = ArrayList<CallOption>()
    arr.append(maxCallRecvMsgSize(s))
    return withDefaultCallOptions(arr)
}

func withDefaultCallOptions(cos: ArrayList<CallOption>): DialOption {
    return newFuncDialOption({dos: DialOptions => {
        dos.callOptions.appendAll(cos)
    }})
}

public func withCodec(c: BaseCodec): DialOption {
    var arr = ArrayList<CallOption>()
    arr.append(callCustomCodec(c))
    return withDefaultCallOptions(arr)
}

public class FuncDialOption <: DialOption {
    var f: (DialOptions) -> Unit

    init (f: (DialOptions) -> Unit) {
        this.f = f
    }

    public func apply(dos: DialOptions) {
        f(dos)
    }
}   