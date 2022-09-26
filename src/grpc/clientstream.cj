/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the StreamDesc class.
 */
package grpc

from protobuf import protobuf.*

from std import time.*
from std import socket.*
from std import math.*
from net import tls.*
from net import http.*
from std import sync.*
from std import collection.*
from compress import zlib.*

from http2 import frame.*
from http2 import buffer.*
from http2 import hpack.*
from http2 import http.*
from http2 import proto.*

/**
 * The interface is Stream
 * @author chenshushen
 * @since 0.30.4
 */
public interface Stream  {
    /*
     * The Function is sendMsg
     *
     * @param m of Any
     *
     * @return Type of ArrayList<UInt8>
     */
    func sendMsg(m: Any): ArrayList<UInt8>

    /*
     * The Function is recvMsg
     *
     * @param output of Any
     * @param data of ArrayList<UInt8>
     *
     * @return Type of Unit
     */
    func recvMsg(output: Any, data: ArrayList<UInt8>): Unit
}

/*
 * The class is StreamDesc
 * @author chenshushen
 * @since 0.30.4
 */
class StreamDesc {
    /* var member streamName type is String */
    var streamName: String = ""

    /* var member serverStreams type is Bool */
    var serverStreams: Bool
    /* var member clientStreams type is Bool */
    var clientStreams: Bool

    /*
     * The Function is init constructor
     *
     * @param serverStreams of Bool
     * @param clientStreams of Bool
     */
    init (serverStreams: Bool, clientStreams: Bool) {
        this.serverStreams = serverStreams
        this.clientStreams = clientStreams
    }
}

/**
 * The class is ClientStream inherited from Stream
 * @author chenshushen
 * @since 0.30.4
 */
public class ClientStream <: Stream{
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
    public func sendMsg(m: Any): ArrayList<UInt8> {
        var (hdr, payload, data) = prepareMsg(m, codec)
        var csAttemp = ClientStreamAttempt(this)
        return csAttemp.sendMsg(cc.getTarget(), method, hdr, payload, data)
    }

    /*
     * The Function is prepareMsg
     *
     * @param m of Any
     * @param codec of BaseCodec
     *
     * @return Type of (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>)
     */
    func prepareMsg(m: Any, codec: BaseCodec): (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>) {
        var data: ArrayList<Byte> = encode(codec, m)
        var (hdr, payload) = msgHeader(data)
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
    public func recvMsg(output: Any, data: ArrayList<UInt8>): Unit {
        if (output is MessageLite){
            (output as MessageLite).getOrThrow().unpack(data)
        }else {
            throw Exception("reply value is not protobuf value")
        }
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
    func sendMsg(target: String, method: String, hdr: ArrayList<Byte>, payload: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8>{
        return t.Write(target + method, hdr, data)
    }
}