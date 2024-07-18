//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   

public import std.io.*
public import std.socket.*
public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.http2.frame.*
public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.buffer.*
public import std.sync.*
public import std.time.*
public import protobuf.*
public import std.collection.*
public import rpc4cj.resolver.*
public import rpc4cj.resolver.manual.*

/* 
    public func withResolvers(rs: resolver.Builder): DialOption
    public func newBuilderWithScheme(scheme: String): Resolver
    public func initialState(s: resolverState) 
    public func build(target: Target): (resolver.Resolver, GrpcError)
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
        var s = resolverState(address: list)
        r.initialState(s)

        var target: Target = Target()
        target.scheme = "passthrough"
        // public func build(target: Target): (resolver.Resolver, GrpcError)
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
        var target: Target = Target()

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
