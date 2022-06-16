package grpc

public class ClientConn {
    private var target: String

    init(target: String) {
        this.target = target
    }

    public func invoke(method: String, input: Any): Any {
        var cs = ClientStream(this, method)
        cs.sendMsg(input)
        return cs.recvMsg()
    }   
}

public func dial(target: String): ClientConn {
    return dialContext(target)
}

func dialContext(target: String): ClientConn {
    var cc: ClientConn= ClientConn(target)
    return cc
}