//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   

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
from rpc4cj import resolver.dns.*
/* 
public func newBuilderWithScheme(scheme: String): Resolver
public func register(b: Builder): Unit
public func newDnsBuilder(): resolver.Builder
public func get(scheme: String): Builder
public func unregisterForTesting(scheme: String): Unit
 */
@Test
public class GRPCResolverTest {
    var returnCode: Int16 = -1
    var port: UInt16 = 0
    var scheme: String = ""
    var manualResolver =ManualResolver(
                                          {_: resolver.Target => },
                                          {_: resolver.ResolveNowOptions => },
                                          { => },
                                          scheme, None
                                        )
    var str_1 :String = ##"
                            你好::>仓颉 
                            \u{20BB7}
                            ￥&*【】
                        "##

    @TestCase
    func testUnregisterForTesting01():Unit{
        scheme = "test"
        manualResolver = newBuilderWithScheme(scheme)
        register(newBuilderWithScheme(scheme))  
        scheme = manualResolver.scheme()
        @Assert(scheme ,"test")

        unregisterForTesting(scheme) //取消注册
        try{
            var _:Builder = get(scheme)
         }catch(e1:Exception){
            println("e1::> ${e1.toString()}")
            @Assert(e1.toString() ,"Exception: not find resolver Builder")
        }

    }


    @TestCase
    func testUnregisterForTesting02():Unit{
        scheme = "此处的scheme未经注册"
        try{
            unregisterForTesting("此处的scheme未经注册") //取消注册,此处的scheme未经注册
         }catch(e2:Exception){
            println("e2::> ${e2.toString()}")
            @Assert(e2.toString().contains("Exception") , true)
            returnCode = 0
        }
        register(newDnsBuilder()) //注册dns
        var _:Builder = get("dns")
        try{
            unregisterForTesting("dns")
        }catch(e3:Exception){
            returnCode = 1
        }

        @Assert(returnCode , 0)
    }

}
