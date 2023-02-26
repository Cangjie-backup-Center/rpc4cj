//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/lib
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj   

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
                                          {target: resolver.Target => },
                                          {rn: resolver.ResolveNowOptions => },
                                          { => },
                                          scheme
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
            var builder:Builder = get(scheme)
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
        var builder:Builder = get("dns")
        try{
            unregisterForTesting("dns")
        }catch(e3:Exception){
            returnCode = 1
        }

        @Assert(returnCode , 0)
    }

}
