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
