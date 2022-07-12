package grpc

from std import random.*
from std import time.*


var randMu: ReentrantMutex = ReentrantMutex()

func randInt64():Int64 {
    randMu.lock()
    let r: Random = Random()
    var time = UInt64(Time.now().nanosecond())
    r.setSeed(time)
    try{
        return r.nextInt64()
    } finally {
        randMu.unlock()
    }
}

func randInt32():Int32 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(Time.now().nanosecond())
    r.setSeed(time)
    try{
        return r.nextInt32()
    } finally {
        randMu.unlock()
    }
}

func randInt16():Int16 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(Time.now().nanosecond())
    r.setSeed(time)
    try{
        return r.nextInt16()
    } finally {
        randMu.unlock()
    }
}

func randFloat64():Float64 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(Time.now().nanosecond())
    r.setSeed(time)
    try{
        return r.nextFloat64()
    } finally {
        randMu.unlock()
    }
}

func randUInt64():UInt64 {
    randMu.lock()
    let r: Random = Random()
    let time = UInt64(Time.now().nanosecond())
    r.setSeed(time)
    try{
        return r.nextUInt64()
    } finally {
        randMu.unlock()
    }
}
