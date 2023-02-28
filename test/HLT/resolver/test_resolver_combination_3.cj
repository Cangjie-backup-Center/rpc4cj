//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/build_data_common.cj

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
from grpc import resolver.passthrough.*
from grpc import internal.resolver.dns.*   


@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0

    @TestCase
    func testWithResolvers01():Unit{
        // public func NewBuilder(): resolver.Builder
        var builder =  NewBuilder()
        // println("scheme:>>${builder.scheme()}")
        @Assert(builder.scheme() ,"dns")
        var dnsBuilder:dnsBuilder = dnsBuilder(
                                                {target: resolver.Target => },
                                                {rn: resolver.ResolveNowOptions => },
                                                { => },
                                                "dns"
                                                )
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        // public func InitialState(s: resolver.State) 
        dnsBuilder.InitialState(s)
        // public func initPassThrough()
        try{
            initPassThrough()
        }catch(e1:Exception){
            returnCode = 1
        } 
        
        @Assert(returnCode ,0)
    }


}
