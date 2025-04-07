/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package rpc4cj.resolver.passthrough

internal import std.collection.*

internal import rpc4cj.resolver.*
internal import rpc4cj.exceptions.*

internal import rpc4cj.resolver.Address as resolverAddress
internal import rpc4cj.resolver.Builder as resolverBuilder
internal import rpc4cj.resolver.Target as resolverTarget
internal import rpc4cj.resolver.Resolver as resolverResolver

/**
 * Package passthrough implements a pass-through resolver. It sends the target
 * name without scheme back to gRPC as resolved address.
 */

var defaultScheme = "passthrough"

/*
 * The class is a pass-through Builder
 * @author chenshushen
 * @since 0.33.5
 */
class passthroughBuilder <: resolverBuilder {
    public func build(target: resolverTarget): (resolverResolver, GrpcError) {
        var r = passthroughResolver(target)
        r.start()
        return (r,NULL_ERR)
    }

    public func scheme(): String {
        return defaultScheme
    }
}

/*
 * The class is a pass-through Resolver
 * @author chenshushen
 * @since 0.33.5
 */
class passthroughResolver <: Resolver {
    var target: Target

    init(target: Target) {
        this.target = target
    }
    
    /*
     * The Function is start a resolver
     */
    func start() {
        var arr =ArrayList<resolverAddress>()
        var addr = Address()
        addr.addr = this.target.endpoint
        arr.append(addr)
    }

    /*
     * The Function is implement the interface Resolver
     */
    public func  resolveNow(_: ResolveNowOptions): Unit {}
    
    /*
     * The Function is implement the interface Resolver
     */
    public func  close() {}

    public func getTarget(): String {
        return this.target.endpoint
    }
}

/*
 * The Function is register a pass-through Builder into system resolver
 */
public func initPassThrough() {
    register(passthroughBuilder())
}