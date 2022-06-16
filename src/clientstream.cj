package grpc

public interface Stream  {
    func sendMsg(m: Any): Unit

    func recvMsg(): Any
}

public class ClientStream <: Stream{
    private var cc: ClientConn
    private var method: String
    private var codec: BaseCodec = BaseCodec()

    init(cc: ClientConn, method: String) {
        this.cc = cc
        this.method = method
    }

    public func sendMsg(m: Any): Unit {
        var (hdr, payload, data) = prepareMsg(m, codec)
    }

    func prepareMsg(m: Any, codec: BaseCodec): (Array<Byte>, Array<Byte>, Array<Byte>) {
        var data: Array<Byte> = encode(codec, m)
        var (hdr, payload) = msgHeader(data)
        return (hdr, payload, data)
    }
    
    public func recvMsg(): Any {
        //TODO
    }
}

