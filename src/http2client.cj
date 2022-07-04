/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import collection.*
from std import convert.*
from std import socket.*
from std import io.*
from net import http.*
from encoding import url.*
from http2 import common.*
from http2 import http.*
from http2 import proto.*

/*
 * The class is Http2Client
 * @author chenshushen
 * @since 0.29.3
 */
class Http2Client {
    func Write(target: String, hdr: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8> {
        let (ip, port) = handleTarget(target)
        let socket: Socket = Socket(TCP, ip, port)
        socket.connect()
        sleep(1000*1000*1000)
        let conn = H2ClientConn.createClientConn(H2Transport(), socket)
        var ss: StringStream = handleData(hdr, data)
        var req: H2Request = H2Request(RequestMethod.POST,"http://${target}")
        req.header.set("content-type","application/grpc")
        req.body = ss
        var reSp: H2Response = conn.doRequest(req)
        return handleResponse(reSp)
    }

    func handleTarget(target: String): (String, UInt16) {
        var ipaddress = target.split('/')[0]
        var address = ipaddress.split(':')
        return (address[0].toString(), parseUInt16(address[1].toString()).getOrThrow())
    }

    func handleData(hdr: ArrayList<Byte>, data: ArrayList<Byte>): StringStream {
        var grpcHdr: Array<UInt8> = Array<UInt8>(hdr)
        var grpcData: Array<UInt8> = Array<UInt8>(data)
        var ss: StringStream = StringStream(String.fromUtf8(grpcHdr))
        ss.appends(String.fromUtf8(grpcData))
        return ss
    }

    func handleResponse(resp: H2Response): ArrayList<UInt8> {
        var data = resp.datas[0].getData()[0].getBuf()
        var dataSize = UInt32(data[1]) << 24
        dataSize += UInt32(data[2]) << 16
        dataSize += UInt32(data[3]) << 8
        dataSize += UInt32(data[4])
        return data[5..5+Int64(dataSize)]
    }
}