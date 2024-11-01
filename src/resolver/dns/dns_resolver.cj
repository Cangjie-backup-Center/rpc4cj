/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.resolver.dns

internal import rpc4cj.resolver.*
internal import rpc4cj.internal.*

/**
 * NewBuilder creates a dnsBuilder which is used to factory DNS resolvers.
 *
 * Deprecated: internal import rpc4cj.resolver and use resolver.get("dns") instead.
 */
public func newDnsBuilder(): Builder {
    return NewBuilder()
}