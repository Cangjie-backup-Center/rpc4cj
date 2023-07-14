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
