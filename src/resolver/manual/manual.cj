/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package resolver.manual
import resolver.*
import exceptions.*

// NewBuilderWithScheme creates a new test resolver builder with the given scheme.
public func newBuilderWithScheme(scheme: String): ManualResolver {
    return ManualResolver(
        {_: resolver.Target => },
        {_: resolver.ResolveNowOptions => },
        { => },
        scheme, None
        )
}

/**
 * The class is a manual resolver builder.
 */
public open class ManualResolver <: resolver.Builder & resolver.Resolver {
    // BuildCallback is called when the Build method is called.  Must not be
    // nil.  Must not be changed after the resolver may be built.
    private var buildCallback: (resolver.Target) -> Unit
    private var resolveNowCallback: (resolver.ResolveNowOptions) -> Unit
    private var closeCallback : () -> Unit
    private var builderScheme: String = ""

    // Fields actually belong to the resolver.
    private var cc: Option<resolver.ClientConn>
    private var bootstrapState: resolver.State = resolver.State()
    //save resolved host address
    public var target: resolver.Target = resolver.Target()

    public init (buildCallback: (resolver.Target) -> Unit,
                 resolveNowCallback: (resolver.ResolveNowOptions) -> Unit,
                 closeCallback: () -> Unit,
                 scheme: String,
                 cc: Option<resolver.ClientConn>
                 ) {
        this.buildCallback = buildCallback
        this.resolveNowCallback = resolveNowCallback
        this.closeCallback = closeCallback
        this.builderScheme = scheme
        this.cc = cc
    }

    public func initialState(s: resolver.State) {
        this.bootstrapState = s
    }

    public func build(target: resolver.Target): (resolver.Resolver, GrpcError) {
        this.buildCallback(target)
        return (this, NULL_ERR)
    }

    public func scheme(): String {
        return this.builderScheme
    }

    public func resolveNow(o: resolver.ResolveNowOptions): Unit {
        this.resolveNowCallback(o)
    }

    // Close is a noop for Resolver.
    public func close(): Unit {
        this.closeCallback()
    }

    // UpdateState calls cc.UpdateState.
    public func updateState(s: resolver.State): GrpcError {
        this.cc.getOrThrow().updateState(s)
    }

    // ReportError calls cc.ReportError.
    public func reportError(err: GrpcError): Unit {
        this.cc.getOrThrow().reportError(err)
    }

    public func getTarget(): String {
        if (this.bootstrapState.addresses.size < 1) {
            throw Exception("empty address list")
        }
        return this.bootstrapState.addresses[0].addr
    }
}
