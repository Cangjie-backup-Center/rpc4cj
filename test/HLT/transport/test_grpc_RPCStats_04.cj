//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj ../utils_test/build_data_common.cj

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
