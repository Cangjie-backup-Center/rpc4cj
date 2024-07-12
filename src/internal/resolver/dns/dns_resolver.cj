/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package internal.resolver.dns

import resolver.*
import exceptions.*

public func NewBuilder(): resolver.Builder {
    return dnsBuilder({_: resolver.Target => },
        {_: resolver.ResolveNowOptions => },
        { => },
        "dns")
}

public class dnsBuilder <: resolver.Builder & resolver.Resolver {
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
                 cc!: Option<resolver.ClientConn> = Option<resolver.ClientConn>.None) {
        this.buildCallback = buildCallback
        this.resolveNowCallback = resolveNowCallback
        this.closeCallback = closeCallback
        this.builderScheme = scheme
        this.cc = cc
    }

    public func InitialState(s: resolver.State) {
        this.bootstrapState = s
    }

    public func build(target: resolver.Target): (resolver.Resolver, GrpcError) {
        this.buildCallback(target)
        this.target = target
        return (this, NULL_ERR)
    }

    public func scheme(): String {
        return this.builderScheme
    }

    public func resolveNow(o: resolver.ResolveNowOptions): Unit{
        this.resolveNowCallback(o)
        var(address,port) = parseTarget(this.target.endpoint)
        this.target.url.Host = address + ":${port}"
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
        return this.target.url.Host
    }
}