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
    public func write(target: String, conn: H2ClientConn, hdr: ArrayList<Byte>, data: ArrayList<Byte>): ArrayList<UInt8> {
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
        for ((k,v) in resp.header){
            println(k)
            if (k.trim() == "grpc-status" || k.trim() =="Grpc-Status") {
                println(v[0].trim())
                handleError(v[0].trim())
            }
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
    
    /*
     * The function is handle received error
     *
     * @param errCode of String
     *
     */
    func handleError(errCode: String): Unit {
        var num: Int64 = 0
        for (u in errCode.utf8View) {
            if (u < b'0' || u > b'9') {
                continue
            }
            var n = u - b'0'
            num = num * 10 + Int64(n)
        }
        match(num) {
            case 0 => ()
            case 1 => throw Exception("CANCELLED ERROR ")
            case 2 => throw Exception("UNKNOWN ERROR")
            case 3 => throw Exception("INVALID_ARGUMENT ERROR")
            case 4 => throw Exception("DEADLINE_EXCEEDED ERROR")
            case 5 => throw Exception("NOT_FOUND ERROR")
            case 6 => throw Exception("ALREADY_EXISTS ERROR")
            case 7 => throw Exception("PERMISSION_DENIED ERROR")
            case 8 => throw Exception("RESOURCE_EXHAUSTED ERROR")
            case 9 => throw Exception("FAILED_PRECONDITION ERROR")
            case 10 => throw Exception("ABORTED ERROR")
            case 11 => throw Exception("OUT_OF_RANGE ERROR")
            case 12 => throw Exception("UNIMPLEMENTED ERROR")
            case 13 => throw Exception("INTERNAL ERROR")
            case 14 => throw Exception("UNAVAILABLE ERROR")
            case 15 => throw Exception("DATA_LOSS ERROR")
            case 16 => throw Exception("UNAUTHENTICATED ERROR")
            case _ => throw Exception("ILLEGAL VALUE")
        }
    }
}