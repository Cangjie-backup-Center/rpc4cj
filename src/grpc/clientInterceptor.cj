/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */
package grpc

//unary interceptor
public interface UnaryInvoker {
    func orderUnaryClientInterceptor(method: String, req: MessageLite, resp: MessageLite): Unit
}

//stream interceptor
public interface StreamClientInterceptor {
    func orderStreamClientInterceptor(method: String): Unit
    func orderStreamClientInterceptorReq(req: MessageLite): Unit
    func orderStreamClientInterceptorResp(resp: MessageLite): Unit
}