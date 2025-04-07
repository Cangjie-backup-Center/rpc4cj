/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars some random func.
 */
package rpc4cj.grpc


/* var member randMu type is ReentrantMutex */
var randMu: ReentrantMutex = ReentrantMutex()

/*
 * The Function is randInt64
 *
 * @return Type of Int64
 */
func randInt64():Int64 {
    randMu.lock()
    let r: Random = Random()
    var time = UInt64(DateTime.now().nanosecond)
    r.seed = time
    try{
        return r.nextInt64()
    } finally {
        randMu.unlock()
    }
}

/*
 * The Function is randInt32
 *
 * @return Type of Int32
 */
func randInt32():Int32 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(DateTime.now().nanosecond)
    r.seed = time
    try{
        return r.nextInt32()
    } finally {
        randMu.unlock()
    }
}

/*
 * The Function is randInt16
 *
 * @return Type of Int16
 */
func randInt16():Int16 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(DateTime.now().nanosecond)
    r.seed = time
    try{
        return r.nextInt16()
    } finally {
        randMu.unlock()
    }
}

/*
 * The Function is randFloat64
 *
 * @return Type of Float64
 */
func randFloat64():Float64 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(DateTime.now().nanosecond)
    r.seed = time
    try{
        return r.nextFloat64()
    } finally {
        randMu.unlock()
    }
}

/*
 * The Function is randUInt64
 *
 * @return Type of UInt64
 */
func randUInt64():UInt64 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(DateTime.now().nanosecond)
    r.seed = time
    try{
        return r.nextUInt64()
    } finally {
        randMu.unlock()
    }
}
