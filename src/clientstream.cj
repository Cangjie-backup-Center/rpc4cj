/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import collection.*
from protobuf import protobuf.*

/**
 * The interface is Stream
 * @author chenshushen
 * @since 0.29.3
 */
public interface Stream  {
    func sendMsg(m: Any): ArrayList<UInt8>

    func recvMsg(output: Any, data: ArrayList<UInt8>): Unit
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

/**
 * The class is ClientStream inherited from Stream
 * @author chenshushen
 * @since 0.29.3
 */
public class ClientStream <: Stream{
    private var cc: ClientConn
    private var method: String = ""
    private var codec: BaseCodec = BaseCodec()

    init(cc: ClientConn, method: String, sd: StreamDesc) {
        this.cc = cc
        this.method = method
    }



    /**
     * The Function is sendMsg
     *
     * @param m of Any
     *
     * @return Type of Unit
     * @since 0.29.3
     */
    public func sendMsg(m: Any): ArrayList<UInt8> {
        var (hdr, payload, data) = prepareMsg(m, codec)
        var csAttemp = ClientStreamAttempt(this)
        return csAttemp.sendMsg(cc.getTarget(), method, hdr, payload, data)
    }

    func prepareMsg(m: Any, codec: BaseCodec): (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>) {
        var data: ArrayList<Byte> = encode(codec, m)
        var (hdr, payload) = msgHeader(data)
        return (hdr, payload, data)
    }

    /**
     * The Function is recvMsg
     *
     * @return Type of Any
     * @since 0.29.3
     */
    public func recvMsg(output: Any, data: ArrayList<UInt8>): Unit {
        if (output is MessageLite){
            (output as MessageLite).getOrThrow().unpack(data)
        }else {
            throw Exception("reply value is not protobuf value")
        }
    }
}

class ClientStreamAttempt {
    private var cs: ClientStream
    private var t: ClientTransport = ClientTransport()
    private var s: TransportStream = TransportStream()

    init(cs: ClientStream){
        this.cs = cs
    }

    func sendMsg(target: String, method: String, hdr: ArrayList<Byte>, payload: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8>{
        return t.Write(target + method, hdr, data)
    }
}