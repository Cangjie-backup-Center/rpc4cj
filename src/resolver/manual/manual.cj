/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.resolver.manual

internal import rpc4cj.resolver.*
internal import rpc4cj.exceptions.*

internal import rpc4cj.resolver.State as resolverState

// NewBuilderWithScheme creates a new test resolver builder with the given scheme.
public func newBuilderWithScheme(scheme: String): ManualResolver {
    return ManualResolver(
        {_: Target => },
        {_: ResolveNowOptions => },
        { => },
        scheme, None
        )
}

/**
 * The class is a manual resolver builder.
 */
public open class ManualResolver <: Builder & Resolver {
    // BuildCallback is called when the Build method is called.  Must not be
    // nil.  Must not be changed after the resolver may be built.
    private var buildCallback: (Target) -> Unit
    private var resolveNowCallback: (ResolveNowOptions) -> Unit
    private var closeCallback : () -> Unit
    private var builderScheme: String = ""

    // Fields actually belong to the resolver.
    private var cc: Option<ClientConn>
    private var bootstrapState: resolverState = resolverState()
    //save resolved host address
    public var target: Target = Target()

    public init (buildCallback: (Target) -> Unit,
                 resolveNowCallback: (ResolveNowOptions) -> Unit,
                 closeCallback: () -> Unit,
                 scheme: String,
                 cc: Option<ClientConn>
                 ) {
        this.buildCallback = buildCallback
        this.resolveNowCallback = resolveNowCallback
        this.closeCallback = closeCallback
        this.builderScheme = scheme
        this.cc = cc
    }

    public func initialState(s: resolverState) {
        this.bootstrapState = s
    }

    public func build(target: Target): (Resolver, GrpcError) {
        this.buildCallback(target)
        return (this, NULL_ERR)
    }

    public func scheme(): String {
        return this.builderScheme
    }

    public func resolveNow(o: ResolveNowOptions): Unit {
        this.resolveNowCallback(o)
    }

    // Close is a noop for Resolver.
    public func close(): Unit {
        this.closeCallback()
    }

    // UpdateState calls cc.UpdateState.
    public func updateState(s: resolverState): GrpcError {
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
