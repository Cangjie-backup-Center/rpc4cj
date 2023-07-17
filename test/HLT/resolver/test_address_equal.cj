//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf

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
from rpc4cj import resolver.*
from rpc4cj import attributes.*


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
