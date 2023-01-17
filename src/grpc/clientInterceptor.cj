package grpc

//unary interceptor
public interface UnaryInvoker {
    func orderUnaryClientInterceptor(method: String, req: Message, resp: Message): Unit
}

//stream interceptor
public interface StreamClientInterceptor {
    func orderStreamClientInterceptor(method: String): Unit
    func orderStreamClientInterceptorReq(req: Message): Unit
    func orderStreamClientInterceptorResp(resp: Message): Unit
}