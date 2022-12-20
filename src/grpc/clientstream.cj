/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the StreamDesc class.
 */
package grpc


/**
 * The class is ClientStream inherited from Stream
 * @author chenshushen
 * @since 0.30.4
 */
public class ClientStream <: GrpcStream {
    /* var member cc type is ClientConn */
    private var cc: ClientConn
    /* var member method type is String */
    private var method: String = ""
    /* var member codec type is BaseCodec */
    private var codec: BaseCodec = BaseCodec()

    /*
     * The Function is init constructor
     *
     * @param cc of ClientConn
     * @param method of String
     * @param sd of StreamDesc
     */
    init(cc: ClientConn, method: String, sd: StreamDesc) {
        this.cc = cc
        this.method = method
    }



    /**
     * The Function is sendMsg
     *
     * @param m of Any
     *
     * @return Type of ArrayList<UInt8>
     */
    public func sendMsg(m: MessageLite): ArrayList<UInt8> {
        var (hdr, payload, data) = prepareMsg(m, codec)
        var csAttemp = ClientStreamAttempt(this)
        return csAttemp.sendMsg(cc.getTarget(), cc.h2conn.getOrThrow(), method, hdr, payload, data)
    }

    /*
     * The Function is prepareMsg
     *
     * @param m of Any
     * @param codec of BaseCodec
     *
     * @return Type of (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>)
     */
    func prepareMsg(m: MessageLite, codec: BaseCodec): (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>) {
        var data: ArrayList<Byte> = encode(codec, m)
        var (hdr, payload) = msgHeader(data)
        if(!this.cc.compressor.isEmpty()) {
            hdr[0] = COMPRESSION_MADE
        }
        return (hdr, payload, data)
    }

    /**
     * The Function is recvMsg
     *
     * @param output of Any
     * @param data of ArrayList<UInt8>
     *
     * @return Type of Unit
     */
    public func recvMsg(output: MessageLite, data: ArrayList<UInt8>): Unit {
        BaseCodec().unmarshal(data, output)
    }

    /**
     * The Function is doStreamRequest,do stream request
     *
     * @param method of String
     *
     * @return Type of Unit
     */
    public func doStreamRequest(method: String): Unit {
        if (method.isEmpty()) { 
            throw Exception("call method is empty")
        }
        match (cc.dopts.streamInt) {
            case Some(v) => v.orderStreamClientInterceptor(method)
            case None => ()
        }
        var target = this.cc.getTarget() + method
        let req: H2Request = H2Request(RequestMethod.POST,"http://${target}")
        req.header.set("content-type","application/grpc")
        req.header.set("te","trailers")
        var data = Array<UInt8>([0])
        var body = ByteArrayStream()
        body.write(data)
        req.body = body
        this.cc.h2conn.getOrThrow().doStreamRequest(req)
    }

    /**
     * The Function is doStreamRequest,do stream request
     *
     * @param method of String
     *
     * @return Type of Unit
     */
    public func sendStreamMsg(message: MessageLite): Unit {
        match (cc.dopts.streamInt) {
            case Some(v) => v.orderStreamClientInterceptorReq(message)
            case None => ()
        }
        let (hdr, payload, body) = prepareMsg(message, codec)
        let data: ByteArrayStream = handleStreamData(hdr, body)
        try {
            this.cc.h2conn.getOrThrow().sendStreamMsg(data.readToEnd())
        } catch (e: Exception) {
            throw Exception("data send failed")
        }
    }
 

    /*
     * The Function is handleStreamData,do stream request
     *
     * @param hdr of ArrayList<Byte>
     * @param data of ArrayList<Byte>
     *
     * @return Type of ByteArrayStream
     */
    func handleStreamData(hdr: ArrayList<Byte>, data: ArrayList<Byte>): ByteArrayStream {
        let streamHdr: Array<UInt8> = Array<UInt8>(hdr)
        let streamData: Array<UInt8> = Array<UInt8>(data)
        var ss: ByteArrayStream = ByteArrayStream()
        ss.write(streamHdr)
        ss.write(streamData)
        return ss
    }

    /**
     * The Function is closeAndRecv,do stream request
     *
     * @param method of String
     *
     * @return Type of Unit
     */
    public func closeAndRecv(): ReadStream {
        try {
            let res = this.cc.h2conn.getOrThrow().closeAndRecv()
            return ReadStream(Http2Client().handleStreamResponse(res),this.cc.dopts.streamInt)
        } catch (e: Exception) {
            throw Exception("stream close failed")
        }
    }
}

public class ReadStream {
    private var bytebuffer: ArrayList<Array<UInt8>>
    private var index: Int64
    private var size: Int64
    private var streamInt:  Option<StreamClientInterceptor> = Option<StreamClientInterceptor>.None

    protected init(bytebuffer: ArrayList<Array<UInt8>>, streamInt: Option<StreamClientInterceptor>) {
        this.bytebuffer = bytebuffer
        this.index = 0
        this.size = bytebuffer.size
        this.streamInt = streamInt
    }

    public func recv(output: MessageLite): Bool {
        if (index + 1  > size) {
            return false
        }
        recvStreamMsg(output,ArrayList(bytebuffer[index]))
        match (this.streamInt) {
            case Some(v) => v.orderStreamClientInterceptorResp(output)
            case None => ()
        }
        index ++
        return true
    }

    private func recvStreamMsg(output: MessageLite, data: ArrayList<UInt8>): Unit {
        BaseCodec().unmarshal(data, output)
    }
}

/*
 * The class is ClientStreamAttempt
 * @author chenshushen
 * @since 0.30.4
 */
class ClientStreamAttempt {
    /* var member cs type is ClientStream */
    private var cs: ClientStream
    /* var member t type is ClientTransport */
    private var t: ClientTransport = ClientTransport()
    /* var member s type is TransportStream */
    private var s: TransportStream = TransportStream()

    /*
     * The Function is init constructor
     *
     * @param cs of ClientStream
     */
    init(cs: ClientStream){
        this.cs = cs
    }

    /*
     * The Function is sendMsg
     *
     * @param target of String
     * @param method of String
     * @param hdr of ArrayList<Byte>
     * @param payload of ArrayList<Byte>
     * @param data of ArrayList<Byte>
     *
     * @return Type of ArrayList<UInt8>
     */
    func sendMsg(target: String, h2conn: H2ClientConn, method: String, hdr: ArrayList<Byte>, payload: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8>{
        return t.write(target + method, h2conn, hdr, data)
    }
}