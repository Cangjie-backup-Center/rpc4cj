//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf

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
from grpc import resolver.*
from grpc import attributes.*


@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var flag:Bool = false
    var structIns:Address = Address()

    @TestCase
    func testResolver01():Unit{
        flag = structIns.equal(Address())
        @Assert(flag , true)
    }

    @TestCase
    func testResolver02():Unit{
        var addr2 = Address()
        structIns.addr = "123"
        structIns.addrType = 23
        structIns.attributes = attributes.new<Int64,String>(123,"asdas")
        addr2.addrType = 23
        addr2.attributes = attributes.new<Int64,String>(123,"asdas")
        addr2.addr = "123"
        if(!structIns.equal(addr2)) {
            returnCode = 1
        }
        addr2.attributes = attributes.new<Int64,String>(0,"")
        if(!structIns.equal(addr2)) {
            returnCode = 0
        }
        @Assert(returnCode , 0)

    }
}
