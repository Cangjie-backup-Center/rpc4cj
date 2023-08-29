//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj ../utils_test/build_data_common.cj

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

public class SubPerRPCCredentials2<: PerRPCCredentials {
    public func getRequestMetadata(_: ArrayList<String>): (HashMap<String, String>) {
        return HashMap<String, String>()
    }
    public func requireTransportSecurity(): Bool {
        false
    }
}

@Test
public class GRPCServerTest {
    //测试calloption
    @TestCase
    func testCallOption01():Unit{
        @Assert((maxCallRecvMsgSize(1024) is CallOption),true)
        @Assert((maxCallSendMsgSize(1024) is CallOption),true)
        @Assert((maxRetryRPCBufferSize(1024) is CallOption),true)
        @Assert((useCompressor("name") is CallOption),true)
        @Assert((CallContentSubtype("name") is CallOption),true)
        @Assert((waitForReady(true) is CallOption),true)
        @Assert((callCustomCodec(BaseCodec()) is CallOption),true)
        @Assert((forceCodec(BaseCodec()) is CallOption),true)
        @Assert((perRPCCredentials(SubPerRPCCredentials2()) is CallOption),true)
    }
	
}
