/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package rpc4cj.grpc

/*
 * If the input md contains invalid keys or values, Validate returns an error.
 * If the title is not a pseudo title, check the following:
 *  - The title name must contain one or more characters [0-9 a-z_ -.] in this set.
 *  - If the title name ends with the suffix "- bin", the title value will not be validated.
 *  - Otherwise, the header value must contain one or more characters in the set [% x20 -% x7E].
 */
public func validate(md: HashMap<String, Array<String>>): String {
    for ((k, vals) in md) {
        if (UInt32(k[0]) == UInt32(r':')) {
            continue
        }
        let kChars: Array<Rune> = k.toRuneArray()
        for (c in kChars) {
            if (!(c >= r'a' && c <= r'z') && !(c >= r'0' && c <= r'9') && c != r'.' && c != r'-' && c != r'_') {
                return "header key ${k} contains illegal characters not in [0-9a-z-_.]"
            }
        }
        if (k.endsWith("-bin")) {
            continue
        }
        let len: Int64 = vals.size
        for (i in 0..len) {
            let str: String = vals[i]
            if (hasNotPrintable(str)) {
                return "header key ${k} contains value with non-printable ASCII characters"
            }
        }
    }
    return ""
}

//Link all the unary server interceptors into one.
func chainUnaryServerInterceptors(s: Server): Unit {
    //If there is a link blocker, Prepend selects unanint, because unanint will be executed before any other link blocker.
    var interceptors: ArrayList<UnaryServerInterceptor> = s.opts.chainUnaryInts
    match(s.opts.unaryInt) {
        case Some(v) => interceptors.append(v)
        case None => ()
    }

    var chainedInt: Option<UnaryServerInterceptor> = None
    if (interceptors.size == 0) {
        chainedInt = None
    } else if (interceptors.size == 1) {
        chainedInt = Some(interceptors[0])
    } else {
        chainedInt = Some(chainUnaryInterceptors(Array<UnaryServerInterceptor>(interceptors)))
    }
    s.opts.unaryInt = chainedInt
}

func chainUnaryInterceptors(interceptors: Array<UnaryServerInterceptor>): UnaryServerInterceptor {
    func usi(req: Any, info: UnaryServerInfo, handler: UnaryHandler): (MessageLite, GrpcError) {
        let state: State = State()
        func stateNext(req: Any): (MessageLite, GrpcError) {
            if (state.index == interceptors.size - 1) {
                return interceptors[state.index].f(req, info, handler)
            }
            state.index++
            return interceptors[state.index - 1].f(req, info, UnaryHandler(state.nextUnary))
        }
        state.nextUnary = stateNext
        return state.nextUnary(req)
    }
    return UnaryServerInterceptor(usi)
}

//Link all stream server interceptors into one.
func chainStreamServerInterceptors(s: Server): Unit {
    /*
     * If there is a link interceptor, Prepend selects streamInt,
     * because streamInt will execute before any other link interceptor.
     */
    var interceptors: ArrayList<StreamServerInterceptor> = s.opts.chainStreamInts
    match(s.opts.streamInt) {
        case Some(v) => interceptors.append(v)
        case None => ()
    }

    var chainedInt: Option<StreamServerInterceptor> = None
    if (interceptors.size == 0) {
        chainedInt = None
    } else if (interceptors.size == 1) {
        chainedInt = Some(interceptors[0])
    } else {
        chainedInt = Some(chainStreamInterceptors(Array<StreamServerInterceptor>(interceptors)))
    }

    s.opts.streamInt = chainedInt
}

func chainStreamInterceptors(interceptors: Array<StreamServerInterceptor>): StreamServerInterceptor {
    func usi(srv: Any, ss: ServerStream, info: StreamServerInfo, handler: StreamHandler): GrpcError {
        let state: State = State()
        func stateNext(srv: Any, ss: ServerStream): GrpcError {
            if (state.index == interceptors.size - 1) {
                return interceptors[state.index].f(srv, ss, info, handler)
            }
            state.index++
            return interceptors[state.index - 1].f(srv, ss, info, StreamHandler(state.nextStream))
        }
        state.nextStream = stateNext
        return state.nextStream(srv, ss)
    }
    return StreamServerInterceptor(usi)
}
