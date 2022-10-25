/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the Http2Client class.
 */
package transport


/*
 * The class is Http2Client
 * @author chenshushen
 * @since 0.30.4
 */
public class Http2Client {
    /*
     * The Function is Write
     *
     * @param target of String
     * @param hdr of ArrayList<Byte>
     * @param data of ArrayList<Byte>
     *
     * @return Type of ArrayList<UInt8>
     */
    public func write(target: String, hdr: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8> {
        let (ip, port) = handleTarget(target)
        let socket: Socket = Socket(TCP, ip, port)
        socket.connect()
        let conn = H2ClientConn.createClientConn(H2Transport(), socket)
        var ss: ByteArrayStream = handleData(hdr, data)
        var req: H2Request = H2Request(RequestMethod.POST,"http://${target}")
        req.header.set("content-type","application/grpc")
        req.header.set("te","trailers")
        req.body = ss
        var reSp: H2Response = conn.doRequest(req)
        return handleResponse(reSp)
    }

    /*
     * The Function is handleResponse
     *
     * @param resp of H2Response
     *
     * @return Type of ArrayList<UInt8>
     */
    public func handleResponse(resp: H2Response): ArrayList<UInt8> {
        if (resp.status != "200 Ok") {
            throw Exception("receive errer")
        }
        if (!resp.datas.isEmpty()) {
            var ss = resp.body as ByteArrayStream
            var data = ArrayList<UInt8>(ss.getOrThrow().readToEnd())
            var dataSize = UInt32(data[1]) << 24
            dataSize += UInt32(data[2]) << 16
            dataSize += UInt32(data[3]) << 8
            dataSize += UInt32(data[4])

            if (Int64(dataSize) + 5 > data.size) {
                throw Exception("data size error, data size should be ${dataSize} but receive ${data.size}")
            }

            if (Int64(dataSize) == 0) {
                return ArrayList<UInt8>()
            }
            return data[5..5+Int64(dataSize)]
        }
        return ArrayList<UInt8>()
    }
}