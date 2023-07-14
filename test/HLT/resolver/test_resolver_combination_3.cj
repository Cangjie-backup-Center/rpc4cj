//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/build_data_common.cj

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
from rpc4cj import resolver.manual.*
from rpc4cj import resolver.passthrough.*
from rpc4cj import internal.resolver.dns.*   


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
