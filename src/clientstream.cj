package grpc

from std import collection.*

public interface Stream  {
    func sendMsg(m: Any): Unit

    func recvMsg(): Any
}

class StreamDesc {
	var streamName: String = ""

	var serverStreams: Bool
	var clientStreams: Bool

    init (serverStreams: Bool, clientStreams: Bool) {
        this.serverStreams = serverStreams
        this.clientStreams = clientStreams
    }
}

public class ClientStream <: Stream{
    private var cc: ClientConn = ClientConn()
    private var method: String = ""
    private var codec: BaseCodec = BaseCodec()

    init(cc: ClientConn, method: String, sd: StreamDesc) {
        this.cc = cc
        this.method = method
    }

    init() {}

    public func sendMsg(m: Any): Unit {
        var (hdr, payload, data) = prepareMsg(m, codec)
        var csAttemp = ClientStreamAttempt()
        csAttemp.sendMsg(m, hdr, payload, data)
    }

    func prepareMsg(m: Any, codec: BaseCodec): (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>) {
        var data: ArrayList<Byte> = encode(codec, m)
        var (hdr, payload) = msgHeader(data)
        return (hdr, payload, data)
    }
    
    public func recvMsg(): Any {
        //TODO
    }
}

class ClientStreamAttempt {
	private var cs: ClientStream = ClientStream()
	private var t: ClientTransport = ClientTransport()
	private var s: TransportStream = TransportStream()

    init(){}

    func sendMsg(m: Any, hdr: ArrayList<Byte>, payload: ArrayList<Byte>, data: ArrayList<Byte>){
        t.Write(s, hdr, payload)
    }
}