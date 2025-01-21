/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.resolver

internal import std.collection.*
internal import rpc4cj.exceptions.*
internal import rpc4cj.attributes.*
internal import rpc4cj.net.*

var reslover_m = HashMap<String, Builder>()
var defaultScheme = "passthrough"

public interface ClientConn {
    func updateState(state: State): GrpcError
    func reportError(error: GrpcError): Unit
    func newAddress(addresses: ArrayList<Address>): Unit
    func newServiceConfig(serviceConfig: String): Unit
    // ParseServiceConfig(serviceConfigJSON string) *serviceconfig.ParseResult
}

public interface Builder{
    func build(target: Target): (Resolver, GrpcError)

    func scheme(): String
}

public open class ResolveNowOptions{}

public interface Resolver {
    func resolveNow(resolve: ResolveNowOptions): Unit
    func close(): Unit
    func getTarget(): String
}

public struct BuildOptions {
    public var DisableServiceConfig: Bool = false
}

public struct Target {
    public var scheme: String = ""
    public var authority: String = ""
    public var endpoint: String = ""
    public var url: URL = URL()
}

public func resloverGet(scheme: String): Option<Builder> {
    // var b = reslover_m.get(scheme)
    if (reslover_m.contains(scheme)) {
        return reslover_m.get(scheme).getOrThrow()
    }
    return Option<Builder>.None
}

public func setDefaultScheme(scheme: String) {
    defaultScheme = scheme
}

public func getDefaultScheme(): String {
    return defaultScheme
}

public class State {
    // Addresses is the latest set of resolved addresses for the target.
    public var addresses: ArrayList<Address>

    public init (address!: ArrayList<Address> = ArrayList<Address>()) {
        this.addresses = address
    }
}

public struct Address {
    // Addr is the server address on which a connection will be established.
    public var addr: String = ""

    public var serverName: String = ""

    // Type is the type of this address.
    // Deprecated: use Attributes instead.
    public var addrType: AddressType = 0

    public var attributes: Attributes<Int64,String> = Attributes<Int64,String>()

    /*
     * Equal returns whether a and o are identical.  Metadata is compared directly,
     * not with any recursive introspection.
     */
    public func equal(o: Address): Bool {
        return this.addr == o.addr && this.serverName == o.serverName &&
            this.attributes.Equal(o.attributes) &&
            this.addrType == o.addrType
    }
}

type AddressType = UInt8


/**
 * Register registers the resolver builder to the resolver map. b.Scheme will be
 * used as the scheme registered with this builder.
 * NOTE: this function must only be called during initialization time (i.e. in
 * an init() function), and is not thread-safe. If multiple Resolvers are
 * registered with the same name, the one registered last will take effect.
 */
public func register(b: Builder): Unit {
    reslover_m.add(b.scheme(),b)
}

/**
 * UnregisterForTesting removes the resolver builder with the given scheme from the
 * resolver map.
 * This function is for testing only.
 */
public func unregisterForTesting(scheme: String): Unit {
    match(reslover_m.remove(scheme)) {
        case Some(_) => ()
        case None => throw Exception("the scheme ${scheme} is not registered")
    }
}

/**
 * Get returns the resolver builder registered with the given scheme.
 * If no builder is register with the scheme, a exception will be throwed.
 */
public func get(scheme: String): Builder {
    var b = reslover_m.get(scheme)
    match (b) {
        case Some(v) => return v
        case None => throw Exception("not find resolver Builder")
    }
}