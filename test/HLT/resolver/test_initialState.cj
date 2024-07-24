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
    func testResolversInitialState01():Unit{
        var r:ManualResolver = newBuilderWithScheme("passthrough")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"passthrough")
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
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
        var s = resolverState(address: list)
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
        var s = resolverState(address: list)
        try{
            r.initialState(s) 
        }catch(e2:Exception){
            returnCode = 2
        }
        var schemeName2:String = r.scheme()
        // println("schemeName2:> ${schemeName2}")
        @Assert(schemeName2 ,"dns")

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