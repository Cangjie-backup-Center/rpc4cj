/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

package rpc4cj.util

var curState: AtomicInt32 = AtomicInt32(0)

//Returns whether channelz data collection is enabled.
public func isOn(): Bool {
    return curState.compareAndSwap(1, 1)
}

