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

internal import rpc4cj.resolver.ClientConn as resolverClientConn

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0

    @TestCase
    func testWithResolvers01():Unit{
        var r:ManualResolver = newBuilderWithScheme("test")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        println("schemeName::> ${schemeName}")
        setDefaultScheme("test")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
        r.initialState(s)
        try{
            var _:DialOption = withResolvers(r) // 通过class Resolver构造实参
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }

    @TestCase
    func testWithResolvers02():Unit{
       /*  public init (buildCallback: (Target) -> Unit,
                 resolveNowCallback: (ResolveNowOptions) -> Unit,
                 closeCallback: () -> Unit,
                 scheme: String,
                 cc!: Option<resolverClientConn> = Option<resolverClientConn>.None) */
        var r:ManualResolver = ManualResolver(  
                                                {_: Target => },
                                                {_: ResolveNowOptions => },
                                                { => },
                                                "test", None
                                            )
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        println("schemeName::> ${schemeName}")
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
        r.initialState(s)
        try{
            var _:DialOption = withResolvers(r) // 通过class Resolver构造实参
        }catch(e1:Exception){
            returnCode = 1
        }

        @Assert(returnCode ,0)
    }

}
