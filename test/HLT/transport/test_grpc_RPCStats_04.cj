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
@Test
public class OutTrailerTest {
    var cla=Cla_Instance()
    @TestCase
    func testisClient01():Unit{
        var outTrailer=cla.getInstanceCla_OutTrailer()
        @Assert(outTrailer.isClient(),true)
    }
    @TestCase
    func testisClient02():Unit{
        var outTrailer=OutTrailer()
        @Assert(outTrailer.isClient(),false)
    }
}
