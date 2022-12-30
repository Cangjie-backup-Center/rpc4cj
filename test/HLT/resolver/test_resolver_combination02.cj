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
    public func newBuilderWithScheme(scheme: String): Resolver
    public func initialState(s: resolver.State) 
    public func updateState(s: resolver.State): GrpcError
    public func reportError(err: GrpcError): Unit
*/
@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0

    @TestCase
    func testResolverCombination01():Unit{
        returnCode = -1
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
        var error:GrpcError  = GrpcError()
        try{
            error = r.updateState(s)
        }catch(e1:Exception){
            returnCode = 0
        }
        @Assert(error.code ,0)
        error.code = 110
        error.msg = "test reportError with default"
        try{
            r.reportError(error)
        }catch(e2:Exception){
            returnCode = 0
        }
        @Assert(returnCode ,0)
    }

    @TestCase
    func testResolverCombination02():Unit{
        returnCode = 0
        var r:ManualResolver = ManualResolver(  
                                                {target: resolver.Target => },
                                                {rn: resolver.ResolveNowOptions => },
                                                { => },
                                                "passthrough",
                                                cc:Cla_1()
                                            )
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"passthrough")
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)
        var error:GrpcError  = GrpcError()
        try{
            error = r.updateState(s)
        }catch(e1:Exception){
            returnCode = 1
        }
        @Assert(error.code ,11)
        error.code = 110
        error.msg = "test reportError with default"
        try{
            r.reportError(error)
        }catch(e2:Exception){
            println("Exception ::> ${e2}")
            returnCode = 2
        }
        @Assert(returnCode ,0)
    }

    @TestCase
    func testResolverCombination03():Unit{
        returnCode = 0
        var cla_1:Cla_1 = Cla_1()
        var r:ManualResolver = newBuilderWithScheme("dns")
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"dns")

        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)
        var error:GrpcError  = GrpcError()
        try{
            error = cla_1.updateState(s) // 定制
        }catch(e1:Exception){
            returnCode = 1
        }
        @Assert(error.code ,11)
        @Assert(error.msg ,"test updateState")
        try{
            cla_1.reportError(error) // 定制
        }catch(e2:Exception){
            println("Exception ::> ${e2}")
            returnCode = 2
        }

        @Assert(returnCode ,0)
    }


}


 class Cla_1 <:resolver.ClientConn{  // interface ClientConn
   public func updateState(state: resolver.State): GrpcError{
        var bb:ArrayList<Address> = state.addresses
        var code :UInt32 = UInt32(bb[0].addr.size)
        var grpcError:GrpcError = GrpcError()
        grpcError.code = code
        grpcError.msg = "test updateState"
      return grpcError
    }

   public func reportError(error: GrpcError): Unit{
        var msg:String = error.msg
        println("reportErrorTest:> ${msg}")
    }
    public func newAddress(addresses: ArrayList<Address>): Unit{}
    public func newServiceConfig(serviceConfig: String): Unit{}

}