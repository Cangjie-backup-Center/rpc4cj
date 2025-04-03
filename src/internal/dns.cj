/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
package rpc4cj.internal

internal import std.collection.ArrayList
internal import std.net.IPAddress

public func resolveDomain(domain: String): ArrayList<IPAddress> {
    // 使用std的dns解析能力 去除系统api依赖
    let ips = IPAddress.resolve(domain)
    ArrayList(ips)
}
