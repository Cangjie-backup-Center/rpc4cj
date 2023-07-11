/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the DialOptions class.
 */
package grpc

import resolver.*

let HealthChecker = { newStream: (String) -> Any, setConnectivityState: (ConState) -> Unit, serviceName: String => }

/**
 * The interface is DialOption
 * @author chenshushen
 * @since 0.30.4
 */
public interface DialOption {
    /*
     * The Function is apply
     *
     * @param da of DialOptions
     *
     * @return Type of Unit
     */
    func apply(da: DialOptions):Unit
}

/**
 * The class is DialOptions
 * @author chenshushen
 * @since 0.30.4
 */
public class DialOptions{
    /* var member copts type is ConnectOptions */
    var copts: ConnectOptions = ConnectOptions()
    /* var member authority type is String */
    var authority: String = ""
    /* var member bs type is Strategy */
    var bs: Strategy = Exponential(DEFAULT_CONFIG)
    /* var member callOptions type is ArrayList<CallOption> */
    var callOptions: ArrayList<CallOption> = ArrayList<CallOption>()
    var block: Bool = false
    var returnLastError: Bool = false
    var timeout: Duration = Duration.nanosecond*(0)
    var disableServiceConfig: Bool = false
    var disableRetry: Bool = false
    var disableHealthCheck: Bool = false
    var defaultServiceConfigRawJSON: String = ""
    var healthCheckFunc = HealthChecker
    var resolvers = ArrayList<resolver.Builder>()
    var unaryInt:  Option<UnaryInvoker> = Option<UnaryInvoker>.None
    var streamInt:  Option<StreamClientInterceptor> = Option<StreamClientInterceptor>.None

}


func defaultDialOptions(): DialOptions {
    var opts = DialOptions()
    var copts = ConnectOptions()
    opts.healthCheckFunc = HealthChecker
    copts.writeBufferSize = DEFAULT_WRITE_BUF_SIZE
    copts.readBufferSize = DEFAULT_READ_BUF_SIZE
    copts.useProxy = true
    opts.copts = copts
    return opts
}

/**
 * The Function is newFuncDialOption
 *
 * @param f of (DialOptions)->Unit
 *
 * @return Type of FuncDialOption
 */
public func newFuncDialOption(f: (DialOptions) -> Unit ): FuncDialOption {
    return FuncDialOption(f)
}

/**
 * The Function is failOnNonTempDialError
 *
 * @param bol of Bool
 *
 * @return Type of DialOption
 */
public func failOnNonTempDialError(bol: Bool): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.failOnNonTempDialError = bol
    })
}

/**
 * The Function is withAuthority
 *
 * @param str of String
 *
 * @return Type of DialOption
 */
public func withAuthority(str: String): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.authority = str
    })
}

/**
 * The Function is withBackoffConfig
 *
 * @param b of BackoffConfig
 *
 * @return Type of DialOption
 */
public func withBackoffConfig(b: BackoffConfig): DialOption {
    var bc = DEFAULT_CONFIG
    bc.maxDelay = b.maxDelay
    return withBackoff(Exponential(DEFAULT_CONFIG))
}

/**
 * The Function is withBackoff
 *
 * @param bs of Strategy
 *
 * @return Type of DialOption
 */
public func withBackoff(bs: Strategy): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.bs = bs
    })
}

/**
 * The Function is withReadBufferSize
 *
 * @param s of Int64
 *
 * @return Type of DialOption
 */
public func withReadBufferSize(s: Int64): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.readBufferSize = s
    })
}

/**
 * The Function is withInitialWindowSize
 *
 * @param s of Int32
 *
 * @return Type of DialOption
 */
public func withInitialWindowSize(s: Int32): DialOption {
    if (s < 0) {
        throw Exception("WindowSize Illegal Value")
    }
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.initialWindowSize = s
    })
}

/**
 * The Function is withInitialConnWindowSize
 *
 * @param s of Int32
 *
 * @return Type of DialOption
 */
public func withInitialConnWindowSize(s: Int32): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.initialConnWindowSize = s
    })
}

/**
 * The Function is withMaxMsgSize
 *
 * @param s of Int64
 *
 * @return Type of DialOption
 */
public func withMaxMsgSize(s: Int64): DialOption {
    var arr = ArrayList<CallOption>()
    arr.append(maxCallRecvMsgSize(s))
    return withDefaultCallOptions(arr)
}

/*
 * The Function is withDefaultCallOptions
 *
 * @param cos of ArrayList<CallOption>
 *
 * @return Type of DialOption
 */
func withDefaultCallOptions(cos: ArrayList<CallOption>): DialOption {
    return newFuncDialOption({dos: DialOptions => 
        dos.callOptions.appendAll(cos)
    })
}

/**
 * The Function is withCodec
 *
 * @param c of BaseCodec
 *
 * @return Type of DialOption
 */
public func withCodec(c: BaseCodec): DialOption {
    var arr = ArrayList<CallOption>()
    arr.append(callCustomCodec(c))
    return withDefaultCallOptions(arr)
}

/**
 * The Function is withBlock
 *
 * @return Type of DialOption
 */
public func withBlock(): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.block = true
    })
}

/**
 * The Function is withWriteBufferSize
 *
 * @param s of Int64
 *
 * @return Type of DialOption
 */
public func withWriteBufferSize(s: Int64): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.writeBufferSize = s
    })
}

/**
 * The Function is withUserAgent
 *
 * @param s of String
 *
 * @return Type of DialOption
 */
public func withUserAgent(s: String): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.userAgent = s
    })
}

/**
 * The Function is withTimeout
 *
 * @param d of Duration
 *
 * @return Type of DialOption
 */
public func withTimeout(d: Duration): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.timeout = d
    })
}

/**
 * The Function is withReturnConnectionError
 *
 * @return Type of DialOption
 */
public func withReturnConnectionError(): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.block = true
        dos.returnLastError = true
    })
}

/**
 * The Function is withNoProxy
 *
 * @return Type of DialOption
 */
public func withNoProxy(): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.useProxy = false
    })
}

/**
 * The Function is withMaxHeaderListSize
 *
 * @param s of UInt32
 *
 * @return Type of DialOption
 */
public func withMaxHeaderListSize(s: UInt32): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.maxHeaderListSize = s
    })
}

/**
 * The Function is withInsecure
 *
 * @return Type of DialOption
 */
public func withInsecure(): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.copts.transportCredentials = InsecureTC()
    })
}

/**
 * The Function is withDisableServiceConfig
 *
 * @return Type of DialOption
 */
public func withDisableServiceConfig(): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.disableServiceConfig = true
    })
}

/**
 * The Function is withDisableRetry
 *
 * @return Type of DialOption
 */
public func withDisableRetry(): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.disableRetry = true
    })
}

/**
 * The Function is withDisableHealthCheck
 *
 * @return Type of DialOption
 */
public func withDisableHealthCheck(): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.disableHealthCheck = true
    })
}

/**
 * The Function is withDefaultServiceConfig
 *
 * @param s of String
 *
 * @return Type of DialOption
 */
public func withDefaultServiceConfig(s: String): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.defaultServiceConfigRawJSON = s
    })
}

/**
 * The Function is withResolvers
 *
 * @param rs of Builder
 *
 * @return Type of DialOption
 */
public func withResolvers(rs: resolver.Builder): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.resolvers.append(rs)
    })
}

/**
 * The Function is withResolvers
 *
 * @param rs of Builder
 *
 * @return Type of DialOption
 */
public func WithUnaryInterceptor(unary: UnaryInvoker): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.unaryInt = unary
    })
}

/**
 * The Function is withResolvers
 *
 * @param rs of Builder
 *
 * @return Type of DialOption
 */
public func withStreamInterceptor(unary: StreamClientInterceptor): DialOption {
    return newFuncDialOption({dos: DialOptions =>
        dos.streamInt = unary
    })
}

/**
 * The class is FuncDialOption inherited from DialOption
 * @author chenshushen
 * @since 0.30.4
 */
public class FuncDialOption <: DialOption {
    /* var member f type is (DialOptions) -> Unit */
    var f: (DialOptions) -> Unit

    /*
     * The Function is init constructor
     *
     * @param f of (DialOptions)->Unit
     */
    init (f: (DialOptions) -> Unit) {
        this.f = f
    }

    /**
     * The Function is apply
     *
     * @param dos of DialOptions
     */
    public func apply(dos: DialOptions) {
        f(dos)
    }
}   