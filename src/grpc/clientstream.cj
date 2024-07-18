/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the StreamDesc class.
 */
package rpc4cj.grpc

internal import rpc4cj.http2.http.*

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

    private var streamData: SyncQueue<Option<Array<Byte>>> = SyncQueue<Option<Array<Byte>>>()
    private var streamResp: Option<H2Response>  = Option<H2Response>.None

    /*
     * The Function is init constructor
     *
     * @param cc of ClientConn
     * @param method of String
     * @param sd of StreamDesc
     */
    init(cc: ClientConn, method: String) {
        this.cc = cc
        this.method = method
    }



    /**
     * The Function is sendMsg
     *
     * @param m of Any
     *
     * @return Type of Array<UInt8>
     */
    public func sendMsg(m: MessageLite): Array<UInt8> {
        let (hdr, _, data): (Array<Byte>, Array<Byte>, Array<Byte>) = prepareMsg(m, codec)
        var csAttemp = ClientStreamAttempt(this)
        return csAttemp.sendMsg(cc.getTarget(), cc.h2conn.getOrThrow(), method, hdr, data, cc.md)
    }

    /*
     * The Function is prepareMsg
     *
     * @param m of Any
     * @param codec of BaseCodec
     *
     * @return Type of (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>)
     */
    func prepareMsg(m: MessageLite, codec: BaseCodec): (Array<Byte>, Array<Byte>, Array<Byte>) {
        let data: Array<Byte> = encode(codec, m)
        let (hdr, payload): (Array<Byte>, Array<Byte>) = msgHeader(data)
        if(!this.cc.compressor.isEmpty()) {
            hdr[0] = COMPRESSION_MADE
        }
        return (hdr, payload, Array<Byte>(data))
    }

    /**
     * The Function is recvMsg
     *
     * @param output of Any
     * @param data of Array<UInt8>
     *
     * @return Type of Unit
     */
    public func recvMsg(output: MessageLite, data: Array<UInt8>): Unit {
        BaseCodec().unmarshal(ArrayList<UInt8>(data), output)
    }

    /**
     * The Function is doStreamRequest,do stream request
     *
     * @param method of String
     *
     * @return Type of Unit
     */
    public func doStreamRequest(method: String, md!: MetaData = MetaData()): Unit {
        if (method.isEmpty()) { 
            throw Exception("call method is empty")
        }
        match (cc.dopts.streamInt) {
            case Some(v) => v.orderStreamClientInterceptor(method)
            case None => ()
        }
        var target = this.cc.getTarget() + method
        var data = Array<UInt8>([0])
        var body = ByteArrayStream()
        body.write(data)
        let req: H2Request = H2Request(RequestMethod.POST,"http://${target}",body.readToEnd())
        req.header.set("content-type", "application/grpc")
        req.header.set("te", "trailers")
        for ((k,v) in md.md) {
            var i = 0
            while (i<v.size) {
                req.header.set(k, v[i])
                i++
            }
        }

        this.cc.h2conn.getOrThrow().isStream = true
        this.cc.h2conn.getOrThrow().doStreamRequest(req)
        getResp()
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
        let (hdr, _, body): (Array<Byte>, Array<Byte>, Array<Byte>) = prepareMsg(message, codec)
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
    func handleStreamData(hdr: Array<Byte>, data: Array<Byte>): ByteArrayStream {
        var ss: ByteArrayStream = ByteArrayStream()
        ss.write(hdr)
        ss.write(data)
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
            e.printStackTrace()
            throw Exception("stream close failed")
        }
    }

    public func closeSend(): Unit {
        try {
            this.cc.h2conn.getOrThrow().closeSend()
        } catch (e: Exception) {
            e.printStackTrace()
            throw Exception("send close failed")
        }
    }

    private func getResp(): Unit {
        try {
            let res = this.cc.h2conn.getOrThrow().recv()
            this.streamData = res.streamQueue
            this.streamResp = res
        } catch (e: Exception) {
            e.printStackTrace()
            throw Exception("recv  failed")
        }
    }

    public func recv(output: MessageLite): Bool {
        match(streamData.poll()) {
            case None => 
                var resp = streamResp.getOrThrow().getResponse()
                this.cc.h2conn.getOrThrow().finish()
                resolveError(resp)
                return false
            case Some(a)  => 
                var res = a
                while (res.size<5 || getSize(res)+5 != res.size) {
                    match(streamData.poll()) {
                    case None =>  return false
                    case Some(b)  => 
                        var tempdata: Array<Byte> = Array<Byte>(res.size+b.size, item: 0)
                        res.copyTo(tempdata,0,0,res.size)
                        b.copyTo(tempdata,0,res.size,b.size)
                        res = tempdata
                    }
                }
                let data: ArrayList<UInt8> =ArrayList<UInt8>(Http2Client().handleStreamResponse(res))
                BaseCodec().unmarshal(data, output)
                match (this.cc.dopts.streamInt) {
                    case Some(v) => v.orderStreamClientInterceptorResp(output)
                    case None => ()
                }
                return true
            }
    }

    func resolveError(headers: H1Response) {
        var res = headers.header
        let gs: ArrayList<String> = collectArrayList<String>(res.get("grpc-status"))
        if (gs.size > 0) {
            Http2Client().handleError(gs[0].trim())
        }

        let status: ArrayList<String> = collectArrayList<String>(res.get("Grpc-Status"))
        if (status.size > 0) {
            Http2Client().handleError(status[0].trim())
        }
    }

    func getSize(data: Array<Byte>): Int64 {
        var size: Int64 = Int64(data[1]) << 24
        size += Int64(data[2]) << 16
        size += Int64(data[3]) << 8
        size += Int64(data[4])
        return size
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
     * @param hdr of Array<Byte>
     * @param payload of Array<Byte>
     * @param data of Array<Byte>
     *
     * @return Type of Array<UInt8>
     */
    func sendMsg(target: String, h2conn: H2ClientConn, method: String, hdr: Array<Byte>, data: Array<Byte>, md: MetaData): Array<UInt8>{
        return t.write(target + method, h2conn, hdr, data, md)
    }
}