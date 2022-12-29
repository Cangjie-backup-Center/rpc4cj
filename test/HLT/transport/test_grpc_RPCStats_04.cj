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
