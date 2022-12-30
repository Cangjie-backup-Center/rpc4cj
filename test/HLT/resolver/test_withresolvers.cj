//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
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
from std import collection.*
from grpc import resolver.*
from grpc import resolver.manual.*


@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0

    @TestCase
    func testWithResolvers01():Unit{
        var r:ManualResolver = newBuilderWithScheme("test")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        setDefaultScheme("test")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)
        try{
            var dialOption_1:DialOption = withResolvers(r) // 通过class Resolver构造实参
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }

    @TestCase
    func testWithResolvers02():Unit{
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
                                                "test"
                                            )
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        println("schemeName::> ${schemeName}")
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)
        try{
            var dialOption_2:DialOption = withResolvers(r) // 通过class Resolver构造实参
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }

}
