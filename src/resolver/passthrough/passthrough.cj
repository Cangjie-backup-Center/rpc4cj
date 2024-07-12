/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package resolver.passthrough

from std import collection.*

import resolver.*
import exceptions.*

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
class passthroughBuilder <: resolver.Builder {
    public func build(target: resolver.Target): (resolver.Resolver, GrpcError) {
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
class passthroughResolver <: resolver.Resolver {
    var target: resolver.Target

    init(target: resolver.Target) {
        this.target = target
    }
    
    /*
     * The Function is start a resolver
     */
    func start() {
        var arr =ArrayList<resolver.Address>()
        var addr = Address()
        addr.addr = this.target.endpoint
        arr.append(addr)
    }

    /*
     * The Function is implement the interface Resolver
     */
    public func  resolveNow(_: resolver.ResolveNowOptions): Unit {}
    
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
    resolver.register(passthroughBuilder())
}