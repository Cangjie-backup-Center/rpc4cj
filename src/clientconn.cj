package grpc

from std import collection.*

public class ClientConn {
    private var target: String = ""

    init(target: String) {
        this.target = target
    }

    init() {}

    public func invoke(method: String, input: Any): Any {
        var cs = ClientStream(this, method, StreamDesc(false,false))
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