// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.http.*

main (){

    let decode: Decoder = Decoder.newDecode()
    H2Response(decode)

    let h2c: Http2Client = Http2Client()

    try {
        h2c.handleError("a100")
    } catch (e: Exception) {
        println("测试异常！")
        return 0
    }

    println("end")

    return -1
}