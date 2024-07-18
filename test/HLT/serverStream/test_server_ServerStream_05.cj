//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

public import std.io.*
public import std.socket.*
public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.http2.frame.*
public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.buffer.*
public import std.sync.*
public import std.time.*
public import protobuf.*
public import std.collection.*

public class SubServerTransport<:ServerTransport{
    var cla_Instance=Cla_Instance()
    public func handleStreams(_: (Stream) -> Unit, _: (String) -> Unit): Unit{}
    public func writeHeader(_: Stream, _: HashMap<String, Array<String>>): GrpcError{
       return cla_Instance.getInstanceCla_GrpcError()
    }
    public func write(_: Stream, _: Array<UInt8>, _: Array<UInt8>): GrpcError{
       return cla_Instance.getInstanceCla_GrpcError()
    }
    public func writeStatus(_: Stream, _: GrpcError): GrpcError{
       return cla_Instance.getInstanceCla_GrpcError()
    }
    public func close(): Unit{}
    public func getRemoteAddr(): SocketAddress{
       return SocketAddress("127.0.0.1",UInt16(0))
    }
    public func drain(): Unit{}
    public func incrMsgSent(): Unit{}
    public func incrMsgRecv(): Unit{}
    public func context(): Context {return emptyCtx()}
}
@Test
public class ServerStreamTest {
    @TestCase
    func testrecvMsg01():Unit{
         var cla=Cla_1()
         var serverStream=ServerStream(stss:SubServerTransport())
         serverStream.recvMsg(cla)
    }
}
