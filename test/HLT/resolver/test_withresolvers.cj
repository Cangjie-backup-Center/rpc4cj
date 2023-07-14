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
