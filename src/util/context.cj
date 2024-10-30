/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the Context class.
 */
package rpc4cj.util

public interface Context {
    func value(key: Any): Any
}

public class emptyCtx <: Context{

    public func value(_: Any): Any {
        throw NoneValueException("empty Context")
    }
}

public class valueCtx <: Context{
    public var context: Context
    private var key: Any
    private var val: Any

    public init(context: Context, key: Any, val: Any) {
        this.context = context
        this.key = key
        this.val = val
    }

    public func value(key: Any): Any {
        if (((this.key) as String).getOrThrow() == (key as String).getOrThrow()) {
            return this.val
        }
        return value(this.context, key)
    }
}

func value(c: Context, key: Any): Any {
    return c.value(key)
}