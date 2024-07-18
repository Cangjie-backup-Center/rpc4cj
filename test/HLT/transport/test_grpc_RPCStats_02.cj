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
public class OutPayloadTest {
    var cla=Cla_Instance()
    @TestCase
    func testisClient01():Unit{
        var outPayload=cla.getInstanceCla_OutPayload()
        @Assert(outPayload.isClient(),true)
    }
    @TestCase
    func testisClient02():Unit{
        var outPayload=OutPayload(payload:"123")
        @Assert(outPayload.isClient(),false)
    }
    @TestCase
    func testgetOutPayloadAndIsClient01():Unit{
        //public static func getOutPayload(client: Bool, msg: Any, data: Array<UInt8>, payload: Array<UInt8>, t: Time): OutPayload
        var outPayload=OutPayload.getOutPayload(true,"this is outPayload",Array<UInt8>([1,2,3,4,5,6,7,8]),Array<UInt8>([1,2,3,4,5,6,7,8]),DateTime.now())
        @Assert(outPayload.isClient(),true)
    }
    @TestCase
    func testgetOutPayloadAndIsClient02():Unit{
        //public static func getOutPayload(client: Bool, msg: Any, data: Array<UInt8>, payload: Array<UInt8>, t: Time): OutPayload
        var outPayload=OutPayload.getOutPayload(false,"this is outPayload",Array<UInt8>([1,2,3,4,5,6,7,8]),Array<UInt8>([1,2,3,4,5,6,7,8]),DateTime.now())
        @Assert(outPayload.isClient(),false)
    }
}
