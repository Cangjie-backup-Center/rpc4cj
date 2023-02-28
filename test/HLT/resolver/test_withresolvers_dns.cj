//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/lib
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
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
from json import json.*
from std import collection.*
from grpc import resolver.*
from grpc import resolver.manual.*
from grpc import resolver.dns.*


@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0

    @TestCase
    func testWithResolvers01():Unit{
        var r = newDnsBuilder()
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        @Assert(schemeName ,"dns")
        try{
            var dialOption_1:DialOption = withResolvers(r) // 通过newDnsBuilder构造实参
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }

}
