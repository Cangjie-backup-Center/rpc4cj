package grpc

interface Stream  {
    func sendMsg(m: object): Bool

    func recvMsg(m: object): Bool
}

public class ClientStream <: Stream{
    private cc: ClientConn
    private method: String
    private codec: baseCodec
    private cp: Compressor
    private comp: encoding.Compressor

    private attempt: csAttempt

    init(cc: ClientConn, method: String) {
        this.cc = cc
        this.method =method
    }

    public func sendMsg(m: Any): Bool {
        var (hdr, payload, data) = prepareMsg(m, codec, cp, comp)
		csAttempt.sendMsg(m, hdr, payload, data)
	    withRetry()
    }

    func prepareMsg(m: Any, codec: baseCodec, cp: Compressor, comp: encoding.Compressor): (Array<Byte>, Array<Byte>, Array<Byte>) {
	    var data: Array<Byte> = encode(codec, m)
	    var compData: Array<Byte> = compress(data, cp, comp)
	    var (hdr, payload) = msgHeader(data, compData)
	    return (hdr, payload, data)
    }
    
    public func recvMsg(): Any {

    }
}