// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*

from net import http.*
from std import io.*
from std import collection.*

var port: UInt16 = 0
main (){

    let w: ResponseWriteStream = EmptyResponseWriteStream()
    let stats: Array<GrpcHandler> = Array<GrpcHandler>([EmptyGrpcHandler()])

    var bas: ByteArrayStream = ByteArrayStream()
    let str: String = "测试--serveHTTP--通啦"
    bas.write(str.toUtf8Array())
    //var r: HttpRequest = HttpRequest(RequestMethod.POST, "http://127.0.0.1:50055/", bas)
    var header: HttpHeaders = HttpHeaders()
    header.add("Content-Type", "application/grpc")//"application/grpc"
    header.add("grpc-timeout", "20230207M")//"application/grpc"
    header.add("ceshi-k", "ceshi-v")//"-bin"
    var r: HttpRequest = HttpRequestBuilder
        .new()
        .setHeaders(header)
        .method("POST")
        .url("http://127.0.0.1:50055/")
        .version(HTTP2_0)
        .body(str.toUtf8Array())
        .build()
    var res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (!res[1].isNull()) {
        println(1)
        return 1
    }

    let st: ServerHandlerTransport = (res[0] as ServerHandlerTransport).getOrThrow()

    let s: Stream = Stream(isNone: false)
    var md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    md.put(":ceshi", Array<String>(["ceshi-v"]))
    md.put("abc", Array<String>(["123"]))

    var err: GrpcError = s.setHeader(md)
    if (!err.isNull()) {
        println(2)
        return 2
    }

    st.writeCustomHeaders(s)

    return 0
}


public class EmptyGrpcHandler <: GrpcHandler {
    public func tagRPC(_: RPCTagInfo): Unit {}
    public func handleRPC(_: RPCStats): Unit {}
    public func tagConn(_: ConnTagInfo): Unit {}
    public func handleConn(_: ConnStats): Unit {}
}
