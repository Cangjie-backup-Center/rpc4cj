//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj ../utils_test/build_data_common.cj

from std import io.*
from std import socket.*
from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from http2 import frame.*
from http2 import hpack.*
from http2 import buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*

public class SubPerRPCCredentials2<: PerRPCCredentials {
    public func getRequestMetadata(uri: ArrayList<String>): (HashMap<String, String>) {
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
