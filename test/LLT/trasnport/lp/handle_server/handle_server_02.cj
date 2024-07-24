// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*
public import net. tls.*
public import net.http.*
public import std.time.*

var port: UInt16 = 0
main (){

    let w: ResponseWriteStream = EmptyResponseWriteStream()
    var r: HttpRequest = HttpRequestBuilder()
        .method("GET")
        .url("http://127.0.0.1:50055/")
        .version(HTTP2_0)
        .build()
    let stats: Array<GrpcHandler> = Array<GrpcHandler>()
    var res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (res[1].isNull()) {
        println(1)
        return 1
    }

    var bas: ByteArrayStream = ByteArrayStream()
    let str: String = "测试--serveHTTP--通啦"
    bas.write(str.toArray())
    var header: HttpHeaders = HttpHeaders()
    header.add("Content-Type", "abc")//"application/grpc"
    header.add("Content-Type", "application/grpc")//"application/grpc"
    header.add("grpc-timeout", "230207")//"application/grpc"
    r = HttpRequestBuilder()
        .setHeaders(header)
        .method("POST")
        .url("http://127.0.0.1:50055/")
        .version(HTTP2_0)
        .body(str.toArray())
        .build()
    res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (res[1].isNull()) {
        println(2)
        return 2
    }


    res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (res[1].isNull()) {
        println(2)
        return 2
    }




    return 0
}