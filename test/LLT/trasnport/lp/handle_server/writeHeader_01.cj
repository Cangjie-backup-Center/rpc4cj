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
    var r: Request = Request(RequestMethod.POST, "http://127.0.0.1:50055/", bas)
    r.protoMajor = 2

    var header: Header = Header()
    header.add("Content-Type", "application/grpc")//"application/grpc"
    header.add("grpc-timeout", "20230207M")//"application/grpc"
    header.add("ceshi-k", "ceshi-v")//"-bin"

    r.header = header

    var res = ServerHandlerTransport.newServerHandlerTransport(w, r, stats)//(ServerTransport, GrpcError)
    if (!res[1].isNull()) {
        println(1)
        return 1
    }

    let st: ServerTransport = res[0]

    let s: Stream = Stream(isNone: true)
    var md: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    md.put("abc", Array<String>(["123"]))

    var err: GrpcError = st.writeHeader(s, md)
    //println("err = ${err.getError()}")
    if (!err.isNull()) {
        println(2)
        return 2
    }

    err = st.writeHeader(s, md)
    //println("err2 = ${err.getError()}")
    if (err.isNull()) {
        println(3)
        return 3
    }

    return 0
}


public class EmptyGrpcHandler <: GrpcHandler {
    public func tagRPC(info: RPCTagInfo): Unit {}
    public func handleRPC(stats: RPCStats): Unit {}
    public func tagConn(ctInfo: ConnTagInfo): Unit {}
    public func handleConn(cs: ConnStats): Unit {}
}

func streamToUnit(s: Stream): Unit {}

func stringToUnit(s: String): Unit {}
