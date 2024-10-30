/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the MetaData class.
 */
package rpc4cj.grpc


/**
 * The class is MetaData
 * @author chenshushen
 * @since 0.31.4
 */
public class MetaData  {
    /* var member md type is HashMap<String,ArrayList<String>> */
    public var md: HashMap<String,ArrayList<String>> = HashMap<String,ArrayList<String>>()

/*
 * The Function is init constructor
 *
 */
    public init() {}

    /**
     * The Function is init constructor
     *
     * @param m of HashMap<String,ArrayList<String>>
     */
    public init(m: HashMap<String,ArrayList<String>>) {
        for ((k,v) in m){
            var key = k.toAsciiLower()
            md.put(key, v)
        }
    }

    /**
     * The Function is pairs
     *
     * @param kv of ArrayList<String>
     *
     * @return Type of MetaData
     */
    public func pairs(kv: ArrayList<String>): MetaData {
        if ((kv.size)%2 == 1) {
            throw Exception("metadata: Pairs got the odd number of input pairs for metadata: ${kv.size}")
        }
        var i: Int64 = 0
        while (i < kv.size) {
            var key = kv[i].toAsciiLower()
            var val = ArrayList<String>()
            val.append(kv[i+1])
            md.put(key, val)
            i += 2
        }
        return this
    }

    /**
     * The Function is len
     *
     * @return Type of Int64
     */
    public func len(): Int64 {
        return md.size
    }


    /**
     * The Function is copy
     *
     * @return Type of MetaData
     */
    public func copy(): MetaData {
        let arr: Array<MetaData> = [this]
        return join(arr)
    }


    /**
     * The Function is get
     *
     * @param k of String
     *
     * @return Type of ArrayList<String>
     */
    public func get(k: String): ArrayList<String> {
        var key = k.toAsciiLower()
        return md[key]
    }

    /**
     * The Function is set
     *
     * @param k of String
     * @param v of ArrayList<String>
     *
     * @return Type of Unit
     */
    public func set(k: String, v: ArrayList<String>): Unit {
        if (v.isEmpty()) {
            return
        }
        var key = k.toAsciiLower()
        md.put(key, v)
    }

/*
 * The Function is append
 *
 * @param k of String
 * @param v of ArrayList<String>
 *
 * @return Type of Unit
 */
    public func append(k: String, v: ArrayList<String>): Unit {
        if (v.isEmpty()) {
            return
        }
        var key = k.toAsciiLower()
        if (md.contains(key)) {
            var newval = get(key)
            newval.appendAll(v)
            md[key] = newval
            return
        }
        md.put(key,v)
    }

/*
 * The Function is delete
 *
 * @param k of String
 */
    public func delete(k: String) {
        var key = k.toAsciiLower()
        match(md.remove(key)) {
            case Some(_) => ()
            case None => throw Exception("${key} not exist in the metadata")
        }
    }
    
    public operator func[](key: String): ArrayList<String> {
        return this.get(key)
    }

    public operator func[](key: String, value!: ArrayList<String>): Unit {
        return this.set(key, value)
    }

}

/**
 * The Function is DecodeKeyValue
 *
 * @param k of String
 * @param v of String
 *
 * @return Type of (String, String)
 */
public func DecodeKeyValue(k: String, v: String): (String, String) {
    return (k, v)
}

/**
 * The Function is join
 *
 * @param mds of Array<MetaData>
 *
 * @return Type of MetaData
 */
public func join(mds: Array<MetaData>): MetaData {
    var out: MetaData = MetaData()
    for (i in 0..mds.size) {
        let data = mds[i]
        for ((k, v) in data.md) {
            out.append(k, v)
        }
    }
    return out
}

type MD = HashMap<String,ArrayList<String>>

public func fromIncomingContext(ctx: Context): (MD, Bool) {
    var arr: HashMap<String,Array<String>> =(ctx.value("headers") as HashMap<String,Array<String>>).getOrThrow()

	var md = MetaData()
    for ((k,v) in arr) {
        md.set(k,ArrayList(v))
    }
    
	var out: MD = HashMap<String,ArrayList<String>>(md.len())
	for ((k, v) in md.md) {
		var key = k.toAsciiLower()
		out[key] = v
	}
	return (out, true)
}




