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
    func testResolversBuild01():Unit{
        var r:ManualResolver = newBuilderWithScheme("passthrough")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        @Assert(schemeName ,"passthrough")
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)

        var target: resolver.Target = resolver.Target()
        target.scheme = "passthrough"
        // public func build(target: resolver.Target): (resolver.Resolver, GrpcError)
        var buildRes = r.build(target)
        var grpcError:GrpcError = buildRes[1] 
        // println("grpcError::> ${grpcError.code}")
        @Assert(grpcError.code ,0)

        @Assert(returnCode ,0)
    }

    @TestCase
    func testResolversBuild02():Unit{
        var r:ManualResolver = newBuilderWithScheme("dns")
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"dns")
        var target: resolver.Target = resolver.Target()

        try{
            var buildRes = r.build(target) //实参为空Target实例
            var grpcError:GrpcError = buildRes[1] 
            @Assert(grpcError.code ,0)
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }

}
