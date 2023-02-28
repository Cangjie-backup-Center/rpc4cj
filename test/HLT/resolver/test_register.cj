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
 */
@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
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
    func testRegister01():Unit{
        scheme = "test"
        manualResolver = newBuilderWithScheme(scheme)
        try{
            register(newBuilderWithScheme(scheme))  
            var builder:Builder = get(scheme)
            scheme = str_1
            manualResolver = newBuilderWithScheme(scheme)
            register(builder) 
            var builder2 = newDnsBuilder()
            register(builder2)  
        }catch(e1:Exception){
            // println("e1::> ${e1.toString()}")
            returnCode = 1
        }
         @Assert(returnCode ,0)
    }

    @TestCase
    func testRegister02():Unit{
       /*  public init (buildCallback: (resolver.Target) -> Unit,
                 resolveNowCallback: (resolver.ResolveNowOptions) -> Unit,
                 closeCallback: () -> Unit,
                 scheme: String,
                 cc!: Option<resolver.ClientConn> = Option<resolver.ClientConn>.None) */
        // var r:resolver.manual.Resolver = resolver.manual.Resolver(  
        var r:ManualResolver = ManualResolver(  
                                                {target: resolver.Target => },
                                                {rn: resolver.ResolveNowOptions => },
                                                { => },
                                                str_1
                                            )
        register(r)  
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        @Assert(schemeName ,str_1)

    }

     @TestCase
    func testRegister03():Unit{
        var returnFlag: Int16 = -1
        scheme = "未经注册先get"
        manualResolver = newBuilderWithScheme(scheme)
        try{
            var builder:Builder = get(scheme)
            register(newBuilderWithScheme(scheme))  
        }catch(e2:Exception){
            // println("e2::> ${e2.toString()}")
            @Assert(e2.toString() ,"Exception: not find resolver Builder")
            returnFlag = 0
        }
        if(returnFlag == 0){
            returnCode = returnCode
        }
         @Assert(returnCode ,0)
    }

}
