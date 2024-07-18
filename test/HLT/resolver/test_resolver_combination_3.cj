//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/build_data_common.cj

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
public import rpc4cj.resolver.passthrough.*
public import rpc4cj.internal.*   


@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0

    @TestCase
    func testWithResolvers01():Unit{
        // public func NewBuilder(): resolver.Builder
        var builder =  NewBuilder()
        // println("scheme:>>${builder.scheme()}")
        @Assert(builder.scheme() ,"dns")
        var dnsBuilder:dnsBuilder = dnsBuilder(
                                                {_: Target => },
                                                {_: ResolveNowOptions => },
                                                { => },
                                                "dns"
                                                )
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
        // public func InitialState(s: resolverState) 
        dnsBuilder.InitialState(s)
        // public func initPassThrough()
        try{
            initPassThrough()
        }catch(e1:Exception){
            returnCode = 1
        } 
        
        @Assert(returnCode ,0)
    }


}
