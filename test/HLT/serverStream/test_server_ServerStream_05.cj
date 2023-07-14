//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

from std import io.*
from std import socket.*
from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from rpc4cj import http2.frame.*
from rpc4cj import http2.hpack.*
from rpc4cj import http2.buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

public class SubServerTransport<:ServerTransport{
    var cla_Instance=Cla_Instance()
    public func handleStreams(handle: (Stream) -> Unit, traceCtx: (String) -> Unit): Unit{}
    public func writeHeader(s: Stream, md: HashMap<String, Array<String>>): GrpcError{
       return cla_Instance.getInstanceCla_GrpcError()
    }
    public func write(s: Stream, hdr: Array<UInt8>, data: Array<UInt8>): GrpcError{
       return cla_Instance.getInstanceCla_GrpcError()
    }
    public func writeStatus(s: Stream, st: GrpcError): GrpcError{
       return cla_Instance.getInstanceCla_GrpcError()
    }
    public func close(): Unit{}
    public func getRemoteAddr(): SocketAddress{
       return SocketAddress("127.0.0.1",UInt16(0))
    }
    public func drain(): Unit{}
    public func incrMsgSent(): Unit{}
    public func incrMsgRecv(): Unit{}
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
