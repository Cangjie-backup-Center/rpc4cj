//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj ../utils_test/build_data_common.cj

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
