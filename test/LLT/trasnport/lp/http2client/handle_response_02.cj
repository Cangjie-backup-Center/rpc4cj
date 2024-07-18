// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

public import rpc4cj.http2.buffer.*
public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.http.*
public import rpc4cj.http2.frame.*
public import rpc4cj.http2.proto.*

public import compress.zlib.*
public import net.http.*
public import std.io.*

main (){

    let decode: Decoder = Decoder.newDecode()
    let resp: H2Response = H2Response(decode)

    //let headerBlock: ByteBuffer = ByteBuffer(mark: Int64, position: Int64, limit: Int64, capacity: Int64, hbs: Array<Byte>, offset: Int64)
    //let headers: Array<UInt8> = Array<UInt8>([0, 0, 105, 1, 4, 0, 0, 0, 1, 65, 139, 8, 157, 92, 11, 129, 112, 220, 108, 0, 108, 63, 131, 68, 28, 47, 104, 101, 108, 108, 111, 119, 111, 114, 108, 100, 46, 71, 114, 101, 101, 116, 101, 114, 47, 83, 97, 121, 72, 101, 108, 108, 111, 134, 95, 16, 97, 112, 112, 108, 105, 99, 97, 116, 105, 111, 110, 47, 103, 114, 112, 99, 64, 2, 116, 101, 8, 116, 114, 97, 105, 108, 101, 114, 115, 92, 2, 49, 50, 122, 23, 99, 97, 110, 103, 106, 105, 101, 45, 104, 116, 116, 112, 45, 99, 108, 105, 101, 110, 116, 47, 50, 46, 48])
    let headers: Array<UInt8> = Array<UInt8>([65, 139, 8, 157, 92, 11, 129, 112, 220, 108, 0, 108, 63, 131, 68, 28, 47, 104, 101, 108, 108, 111, 119, 111, 114, 108, 100, 46, 71, 114, 101, 101, 116, 101, 114, 47, 83, 97, 121, 72, 101, 108, 108, 111, 134, 95, 16, 97, 112, 112, 108, 105, 99, 97, 116, 105, 111, 110, 47, 103, 114, 112, 99, 64, 2, 116, 101, 8, 116, 114, 97, 105, 108, 101, 114, 115, 92, 2, 49, 50, 122, 23, 99, 97, 110, 103, 106, 105, 101, 45, 104, 116, 116, 112, 45, 99, 108, 105, 101, 110, 116, 47, 50, 46, 48])

    let headerBlock: ByteBuffer = ByteBuffer.wrap(headers)
    let head: HeadersFrame = HeadersFrame(1, 4, headerBlock)
    resp.appendHeader(head)

    let data: Array<Byte> = Array<Byte>([0, 0, 0, 0, 7, 10, 5, 87, 111, 114, 108, 100])

    let bas: ByteArrayStream = ByteArrayStream(36)
    bas.write(data)
    let req: HttpRequest = HttpRequestBuilder().version(HTTP2_0).url("http://127.0.0.1:50055/").method("POST").body(data).build()

    let h2r: H2Request = H2Request(req)
    //let h2r: H2Request = H2Request(decode)

    let data2: Array<Byte> = Array<Byte>([0, 0, 0, 0, 8, 10, 5, 87, 111, 114, 108, 100])
    let dataBlock: ByteBuffer = ByteBuffer.wrap(data2)
    let dataFrame: DataFrame = DataFrame(1, 1, dataBlock)
    resp.appendData(dataFrame)

    resp.rawCreatResponse(h2r)

    let h2c: Http2Client = Http2Client()

    try {
        h2c.handleResponse(resp)
    } catch (e: Exception) {
        e.printStackTrace()
        return 0
    }

    println("end")

    return -1
}