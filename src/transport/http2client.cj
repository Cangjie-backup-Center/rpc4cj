/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the Http2Client class.
 */
package rpc4cj.transport

internal import compress.zlib.*
internal import rpc4cj.http2.http.*
internal import rpc4cj.http2.proto.H2Transport
internal import rpc4cj.http2.tcp.SyncSockClient

var DEFAULT_TIME_OUT: Int64 = 1000 * 1000 * 1000 * 3600 * 2  //default timeout 2 hour
var REFRESH_TIME: Int64 = 10000000;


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
     * @param hdr of Array<Byte>
     * @param data of Array<Byte>
     *
     * @return Type of Array<UInt8>
     */
    public func write(target: String, h2conn: H2ClientConn, hdr: Array<Byte>, data: Array<Byte>, md: HashMap<String,ArrayList<String>>): Array<UInt8> {
        var ss: ByteArrayStream = handleData(hdr, data)
        let req: H2Request = H2Request(RequestMethod.POST,"http://${target}",ss.readToEnd())
        if (hdr[0] == 1) {
            req.header.set("grpc-encoding", "gzip")
        }
        req.header.set("content-type", "application/grpc")
        req.header.set("te", "trailers")
        //req.body = ss
        for ((k,v) in md) {
            var i = 0
            while (i<v.size) {
                req.header.set(k, v[i])
                i++
            }
        }
        let fut: Future<H2Response> = spawn { => 
            try {return h2conn.doRequest(req)}
            catch(e: SocketException) {
                var ipaddress = target.split("/")[0]
                var address = ipaddress.split(":")
                var ip = address[0].toString()
                var port = UInt16.parse(address[1].toString())
                let socket: TcpSocket = TcpSocket(ip, port)
                socket.connect()
                var nh2conn = H2ClientConn.createClientConn(H2Transport(), SyncSockClient.build(socket))
                return nh2conn.doRequest(req)
            }
            
        }
        //process Timeout
        let res: Option<H2Response> = fut.get(Duration.nanosecond * DEFAULT_TIME_OUT)
        match (res) {
            case Some(v) => return handleResponse(v)
            case None => throw Exception("gprc request timeout")
        }
    }

    /*
     * The Function is handleResponse
     *
     * @param resp of H2Response
     *
     * @return Type of Array<UInt8>
     */
    public func handleResponse(resp: H2Response): Array<UInt8> {
        var compress: String = ""
        if (resp.resp.status != "200 Ok") {
            throw Exception("receive errer")
        }
        for ((k,vv) in resp.resp.header){
            let strKey: String = k.trimAscii()
            if (strKey == "grpc-status" || strKey == "Grpc-Status") {
                let v: ArrayList<String> = collectArrayList<String>(vv)
                handleError(v[0].trimAscii())
            } else if (strKey == "grpc-encoding" || strKey == "Grpc-Encoding") {
                let v: ArrayList<String> = collectArrayList<String>(vv)
                compress = v[0].trimAscii()
            }
        }
        if (!resp.data.isEmpty()) {
            var ss = resp.resp.body as SyncByteArrayStream
            var data: Array<UInt8> = ss.getOrThrow().bytes()
            var dataSize: Int64 = Int64(data[1]) << 24
            dataSize += Int64(data[2]) << 16
            dataSize += Int64(data[3]) << 8
            dataSize += Int64(data[4])

            if (dataSize + 5 > data.size) {
                throw Exception("data size error, data size should be ${dataSize} but receive ${data.size}")
            }

            if (dataSize == 0) {
                return EMPTY_ARRAY_UINT8
            }
            if (data[0] == 1) {
                if (compress.isEmpty() || compress != "gzip") {
                    throw Exception("unknow compress method")
                }
                var buf: ByteArrayStream = ByteArrayStream(1024)
                var dc: DecompressOutputStream = DecompressOutputStream(buf, wrap: GzipFormat, bufLen: 1024)
                let temp: Array<Byte> = data[5..5+dataSize]
                dc.write(temp)
                dc.flush()
                dc.close()
                let uncompressdata: Array<Byte> = buf.readToEnd()
                return uncompressdata
            }
            return data[5..5+dataSize]
        }
        return EMPTY_ARRAY_UINT8
    }

    /*
     * The Function is handleResponse
     *
     * @param resp of H2Response
     *
     * @return Type of ArrayList<UInt8>
     */
    public func handleStreamResponse(resp: H2Response): ArrayList<Array<UInt8>> {
        var compress: String = ""
        if (resp.resp.status != "200 Ok") {
            throw Exception("receive errer")
        }
        for ((k,vv) in resp.resp.header){
            let strKey: String = k.trimAscii()
            if (strKey == "grpc-status" || strKey =="Grpc-Status") {
                let v: ArrayList<String> = collectArrayList<String>(vv)
                handleError(v[0].trimAscii())
            } else if (strKey == "grpc-encoding" || strKey == "Grpc-Encoding") {
                let v: ArrayList<String> = collectArrayList<String>(vv)
                compress = v[0].trimAscii()
            }
        }
        var res: ArrayList<Array<UInt8>> = ArrayList<Array<UInt8>>()
        let dataframes: Array<DataFrame> = resp.data
        let len: Int64 = dataframes.size
        let byteArray: ByteArrayStream = ByteArrayStream()
        for (i in 0..len) {
            let dataframe: DataFrame = dataframes[i]
            for (v in dataframe.data) {
                byteArray.write(ByteBufferToArray(v))
            }
            let data: Array<Byte> = byteArray.readToEnd()
            if(data.size < 5) {
                continue
            }
            let size: Int64 = getSize(data)
            if (size == 0) {
                continue
            }
            if (data[0] == 1) {
                if (compress.isEmpty() || compress != "gzip") {
                    throw Exception("unknow compress method")
                }
                var buf: ByteArrayStream = ByteArrayStream(1024)
                var dc: DecompressOutputStream = DecompressOutputStream(buf, wrap: GzipFormat, bufLen: 1024)
                var temp: Array<Byte> = data[5..5+size]
                dc.write(temp)
                dc.flush()
                dc.close()
                var uncompressdata = buf.readToEnd()
                res.append(uncompressdata)
                continue
            }
            res.append(data[5..5+size])
        }
        return res
    }

    public func handleErr(resp: H1Response): Unit {
        let head = resp.header
        var compress: String = ""
        for ((k,vv) in head){
            let strKey: String = k.trimAscii()
            if (strKey == "grpc-status" || strKey =="Grpc-Status") {
                let v: ArrayList<String> = collectArrayList<String>(vv)
                handleError(v[0].trimAscii())
            } else if (strKey == "grpc-encoding" || strKey == "Grpc-Encoding") {
                let v: ArrayList<String> = collectArrayList<String>(vv)
                compress = v[0].trimAscii()
            }
        }
        if (!compress.isEmpty() && compress != "gzip") {
            throw Exception("unknow compress method")
        }
    }

    public func handleStreamResponse(dataframe: Array<Byte>): Array<UInt8> {
            let data: Array<Byte> = dataframe
            if(data.size < 5) {
                return Array<UInt8>()
            }
            let size: Int64 = getSize(data)
            if (size == 0) {
                 return Array<UInt8>()
            }
            if (data[0] == 1) {
                var buf: ByteArrayStream = ByteArrayStream(0)
                var dc: DecompressOutputStream = DecompressOutputStream(buf, wrap: GzipFormat, bufLen: 1024)
                var temp: Array<Byte> = data[5..5+size]
                dc.write(temp)
                dc.flush()
                dc.close()
                var uncompressdata = buf.readToEnd()
                return (uncompressdata)
            }
            return (data[5..5+size])
    }

    func getSize(data: Array<Byte>): Int64 {
        var size: Int64 = Int64(data[1]) << 24
        size += Int64(data[2]) << 16
        size += Int64(data[3]) << 8
        size += Int64(data[4])
        if (size + 5 > data.size) {
            throw Exception("data size error, data size should be ${size} but receive ${data.size}")
        }
        return size
    }
    
    /*
     * The function is handle received error
     *
     * @param errCode of String
     *
     */
    public func handleError(errCode: String): Unit {
        var num: Int64 = 0
        for (u in errCode.toArray()) {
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

/*
 * The function is set timeout value
 *
 * @param ns of Int64
 *
 */
public func setGrpcTimeout(ns: Int64): Unit {
    if (ns < 0) {
        throw Exception("Illegal Value ")
    }
    DEFAULT_TIME_OUT = ns
}

/*
 * The function is set request cache refresh time
 *
 * @param ns of Int64
 *
 */
public func setRefreshTime(ns: Int64): Unit {
    if (ns < 0) {
        throw Exception("Illegal Value ")
    }
    REFRESH_TIME = ns
}

/*
 * The function is get current request cache refresh time
 *
 * @return ns of Int64
 *
 */
public func getRefreshTime(): Int64 {
    return REFRESH_TIME
}

/*
 * The Function is handleData
 *
 * @param hdr of Array<Byte>
 * @param data of Array<Byte>
 *
 * @return Type of StringStream
 */
func handleData(hdr: Array<Byte>, data: Array<Byte>): ByteArrayStream {
    if(hdr[0] == 1) {
        let compdata: Array<Byte> = compress(data)
        let header: Array<Byte> = newmsgHeader(compdata)
        var ss: ByteArrayStream = ByteArrayStream()
        ss.write(header)
        ss.write(compdata)
        return ss
    }
    var ss: ByteArrayStream = ByteArrayStream()
    ss.write(hdr)
    ss.write(data)
    return ss
}