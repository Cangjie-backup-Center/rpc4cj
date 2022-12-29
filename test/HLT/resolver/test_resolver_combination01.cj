//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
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
from std import collection.*
from grpc import resolver.*
from grpc import resolver.manual.*

/* 
    public func initialState(s: resolver.State) 
    public func build(target: resolver.Target): (resolver.Resolver, GrpcError)
    public func resolveNow(o: resolver.ResolveNowOptions): Unit
    public func close(): Unit
*/

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0
    var manualResolver = ManualResolver(
                                          {target: resolver.Target => },
                                          {rn: resolver.ResolveNowOptions => },
                                          Cla_1().closeTest,
                                          "测试Resolver"
                                        )

    @TestCase
    func testResolverCombination01():Unit{
        register(manualResolver)  
        var schemeName:String = manualResolver.scheme()
        println("schemeName::> ${schemeName}")
        @Assert(schemeName ,"测试Resolver")

        var target: resolver.Target = resolver.Target()
        target.scheme = schemeName
        var buildRes = manualResolver.build(target)
        var grpcError:GrpcError = buildRes[1] 
        @Assert(grpcError.code ,0)
        try{
            // public func resolveNow(o: resolver.ResolveNowOptions): Unit
            manualResolver.resolveNow(Cla_1()) // 个性化定制
        }catch(e1:Exception){
            returnCode = 1
        }
        try{
            manualResolver.close() // 
        }catch(e2:Exception){
            returnCode = 2
        }

        @Assert(returnCode ,0)
    }

    @TestCase
    func testResolverCombination02():Unit{
        var r:ManualResolver = newBuilderWithScheme("dns")
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"dns")
        var target: resolver.Target = resolver.Target()

        try{
            var buildRes = r.build(target) //实参为空Target实例
            var grpcError:GrpcError = buildRes[1] 
            @Assert(grpcError.code ,0)
            r.resolveNow(ResolveNowOptions()) //默认构造
            r.close()
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }


}


public class Cla_1 <:ResolveNowOptions{  // public open class ResolveNowOptions{}
    public var schemeName:String = "ResolveNowOptions"
    func getAddressList(len:Int64):ArrayList<Address> {
        var addr1 = Address()
        var addressList:ArrayList<Address> = ArrayList<Address>()
        for(i in 0..len){
            if(i % 2 == 0){
                addr1.addr = "127.0.0.1:${i}"
            }
            addressList.append(addr1)
        }
        return addressList
    }

    func closeTest():Unit{
       var ins:ArrayList<Address> =  getAddressList(10)
        var addr = ins[0].addr
        println(addr)
    }

}