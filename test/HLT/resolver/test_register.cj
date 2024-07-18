//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   

internal import rpc4cj.resolver.ClientConn as resolverClientConn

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
public import rpc4cj.resolver.dns.*
/* 
public func newBuilderWithScheme(scheme: String): Resolver
public func register(b: Builder): Unit
public func newDnsBuilder(): resolver.Builder
public func get(scheme: String): Builder
 */
@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0
    var scheme: String = ""
    var manualResolver =ManualResolver(
                                          {_: Target => },
                                          {_: ResolveNowOptions => },
                                          { => },
                                          scheme, None
                                        )
    var str_1 :String = ##"
                            你好::>仓颉 
                            \u{20BB7}
                            ￥&*【】
                        "##

    @TestCase
    func testRegister01():Unit{
        scheme = "test"
        manualResolver = newBuilderWithScheme(scheme)
        try{
            register(newBuilderWithScheme(scheme))  
            var builder:Builder = get(scheme)
            scheme = str_1
            manualResolver = newBuilderWithScheme(scheme)
            register(builder) 
            var builder2 = newDnsBuilder()
            register(builder2)  
        }catch(e1:Exception){
            // println("e1::> ${e1.toString()}")
            returnCode = 1
        }
         @Assert(returnCode ,0)
    }

    @TestCase
    func testRegister02():Unit{
       /*  public init (buildCallback: (Target) -> Unit,
                 resolveNowCallback: (ResolveNowOptions) -> Unit,
                 closeCallback: () -> Unit,
                 scheme: String,
                 cc!: Option<resolverClientConn> = Option<resolverClientConn>.None) */
        var r:ManualResolver = ManualResolver(  
                                                {_: Target => },
                                                {_: ResolveNowOptions => },
                                                { => },
                                                str_1, None
                                            )
        register(r)  
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        @Assert(schemeName ,str_1)

    }

     @TestCase
    func testRegister03():Unit{
        var returnFlag: Int16 = -1
        scheme = "未经注册先get"
        manualResolver = newBuilderWithScheme(scheme)
        try{
            var _:Builder = get(scheme)
            register(newBuilderWithScheme(scheme))  
        }catch(e2:Exception){
            // println("e2::> ${e2.toString()}")
            @Assert(e2.toString() ,"Exception: not find resolver Builder")
            returnFlag = 0
        }
        if(returnFlag == 0){
            returnCode = returnCode
        }
         @Assert(returnCode ,0)
    }

}
