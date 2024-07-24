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
    let headers: Array<UInt8> = Array<UInt8>([65, 139, 8, 157, 92, 11, 129, 112, 220, 108, 0, 108, 63, 131, 68, 149, 98, 114, 209, 65, 252, 30, 202, 36, 95, 21, 133, 42, 75, 99, 27, 135, 235, 25, 104, 160, 255, 134, 95, 139, 29, 117, 208, 98, 13, 38, 61, 76, 77, 101, 100, 92, 2, 49, 50, 64, 138, 154, 202, 200, 177, 106, 33, 228, 53, 83, 127, 131, 155, 217, 171, 122, 144, 32, 234, 155, 161, 138, 180, 233, 77, 107, 18, 131, 22, 164, 176, 37, 193, 64, 2, 116, 101, 134, 77, 131, 53, 5, 177, 31])

    let headerBlock: ByteBuffer = ByteBuffer.wrap(headers)
    let head: HeadersFrame = HeadersFrame(1, 4, headerBlock)
    resp.appendHeader(head)

    let data: Array<Byte> = Array<Byte>([0, 0, 0, 0, 7, 10, 5, 87, 111, 114, 108, 100])

    let bas: ByteArrayStream = ByteArrayStream(36)
    bas.write(data)
    let req: HttpRequest = HttpRequestBuilder().version(HTTP2_0).url("http://127.0.0.1:50055/").method("POST").body(data).build()

    let h2r: H2Request = H2Request(req)
    //let h2r: H2Request = H2Request(decode)

    let data2: Array<Byte> = Array<Byte>([1, 0, 0, 0, 206, 31, 139, 8, 0, 0, 0, 0, 0, 0, 0, 236, 152, 3, 114, 3, 0, 16, 69, 211, 198, 118, 106, 219, 110, 108, 219, 182, 109, 251, 234, 185, 200, 63, 193, 206, 236, 44, 222, 251, 132, 189, 125, 34, 137, 76, 161, 210, 232, 12, 38, 139, 205, 225, 242, 248, 2, 161, 72, 44, 57, 56, 60, 58, 62, 57, 61, 59, 191, 184, 188, 186, 190, 185, 189, 187, 127, 120, 124, 122, 126, 121, 125, 123, 255, 248, 252, 250, 254, 249, 253, 251, 151, 202, 228, 10, 165, 74, 173, 209, 234, 244, 6, 163, 201, 108, 177, 218, 236, 14, 167, 203, 237, 241, 250, 252, 129, 96, 40, 28, 137, 198, 226, 137, 100, 42, 157, 201, 230, 242, 133, 98, 169, 92, 169, 214, 234, 141, 102, 171, 221, 233, 246, 250, 131, 225, 104, 60, 153, 206, 230, 139, 229, 106, 189, 217, 162, 62, 250, 143, 249, 195, 254, 225, 254, 224, 254, 226, 255, 224, 255, 130, 63, 192, 95, 224, 79, 240, 55, 252, 3, 254, 5, 255, 132, 127, 35, 127, 64, 254, 130, 252, 105, 55, 218, 141, 191, 1, 0, 95, 181, 226, 13, 0, 20, 0, 0])
    let dataBlock: ByteBuffer = ByteBuffer.wrap(data2)
    let dataFrame: DataFrame = DataFrame(1, 1, dataBlock)
    resp.appendData(dataFrame)

    resp.rawCreatResponse(h2r)

    //for ((k,v) in resp.header){
    //    //let strKey: String = k.trim()
    //    println("(k, v) = (${k}, ${v})")
    //}

    let h2c: Http2Client = Http2Client()
    let res: Array<UInt8> = h2c.handleResponse(resp)

    let inbuf: Array<Byte> = Array<Byte>(1024 * 5, {i => UInt8(i % 128)})
    if (res != inbuf) {
        println(-1)
        return -1
    }

    println("end")

    return 0
}