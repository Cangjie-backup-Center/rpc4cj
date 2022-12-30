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
        var outPayload=OutPayload.getOutPayload(true,"this is outPayload",Array<UInt8>([1,2,3,4,5,6,7,8]),Array<UInt8>([1,2,3,4,5,6,7,8]),Time.now())
        @Assert(outPayload.isClient(),true)
    }
    @TestCase
    func testgetOutPayloadAndIsClient02():Unit{
        //public static func getOutPayload(client: Bool, msg: Any, data: Array<UInt8>, payload: Array<UInt8>, t: Time): OutPayload
        var outPayload=OutPayload.getOutPayload(false,"this is outPayload",Array<UInt8>([1,2,3,4,5,6,7,8]),Array<UInt8>([1,2,3,4,5,6,7,8]),Time.now())
        @Assert(outPayload.isClient(),false)
    }
}
