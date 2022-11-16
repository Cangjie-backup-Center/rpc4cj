package resolver.dns

import resolver.*
import internal.resolver.dns.*

/**
 * NewBuilder creates a dnsBuilder which is used to factory DNS resolvers.
 *
 * Deprecated: import resolver and use resolver.get("dns") instead.
 */
public func newDnsBuilder(): resolver.Builder {
    return internal.resolver.dns.NewBuilder()
}