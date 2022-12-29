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
    public func withResolvers(rs: resolver.Builder): DialOption
    public func newBuilderWithScheme(scheme: String): Resolver
    public func initialState(s: resolver.State) 
    public func build(target: resolver.Target): (resolver.Resolver, GrpcError)
*/

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0

    @TestCase
    func testResolversInitialState01():Unit{
        var r:ManualResolver = newBuilderWithScheme("passthrough")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"passthrough")
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)

        @Assert(returnCode ,0)
    }

    @TestCase
    func testResolversInitialState02():Unit{
        var r:ManualResolver = newBuilderWithScheme("dns")
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"dns")

        var list = ArrayList<Address>()
        var addr1 = Address() //空实例
        // addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        try{
            r.initialState(s)
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }

    @TestCase
    func testResolversInitialState03():Unit{
        var r:ManualResolver = newBuilderWithScheme("dns")
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"dns")

        var list:ArrayList<Address> = getAddressList(520) //批量
        var s = resolver.State(address: list)
        try{
            r.initialState(s) 
        }catch(e2:Exception){
            returnCode = 2
        }
        var schemeName2:String = r.scheme()
        // println("schemeName2:> ${schemeName2}")
        @Assert(schemeName ,"dns")

        @Assert(returnCode ,0)
    }

}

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