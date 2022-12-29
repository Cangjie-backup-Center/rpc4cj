//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj    ../utils_test/build_data_common.cj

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

@Test
public class GRPCServerTest {
    @TestCase
    func testwithMaxHeaderListSize():Unit{
        @Assert((withMaxHeaderListSize(UInt32(8)) is DialOption),true)
    }
    @TestCase
    func testwithInsecure():Unit{
        @Assert((withInsecure() is DialOption),true)
    }
    @TestCase
    func testwithDisableServiceConfig():Unit{
        @Assert((withDisableServiceConfig() is DialOption),true)
    }
    @TestCase
    func testwithDisableRetry():Unit{
        @Assert((withDisableRetry() is DialOption),true)
    }
    @TestCase
    func testwithDisableHealthCheck():Unit{
     @Assert((withDisableHealthCheck() is DialOption),true)
    }
    @TestCase
    func testwithDefaultServiceConfig():Unit{
        @Assert((withDefaultServiceConfig("dail") is DialOption),true)
    }
}
