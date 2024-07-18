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
    public func initialState(s: resolverState) 
    public func build(target: Target): (resolver.Resolver, GrpcError)
    public func resolveNow(o: ResolveNowOptions): Unit
    public func close(): Unit
*/

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0
    var manualResolver = ManualResolver(
                                          {_: Target => },
                                          {_: ResolveNowOptions => },
                                          Cla_1().closeTest,
                                          "测试Resolver", None
                                        )

    @TestCase
    func testResolverCombination01():Unit{
        register(manualResolver)  
        var schemeName:String = manualResolver.scheme()
        println("schemeName::> ${schemeName}")
        @Assert(schemeName ,"测试Resolver")

        var target: Target = Target()
        target.scheme = schemeName
        var buildRes = manualResolver.build(target)
        var grpcError:GrpcError = buildRes[1] 
        @Assert(grpcError.code ,0)
        try{
            // public func resolveNow(o: ResolveNowOptions): Unit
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
        var target: Target = Target()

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