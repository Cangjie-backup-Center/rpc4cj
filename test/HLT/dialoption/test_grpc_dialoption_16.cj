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
