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

internal import rpc4cj.resolver.ClientConn as resolverClientConn

/* 
    public func newBuilderWithScheme(scheme: String): Resolver
    public func initialState(s: resolverState) 
    public func updateState(s: resolverState): GrpcError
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
        var s = resolverState(address: list)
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
                                                {_: Target => },
                                                {_: ResolveNowOptions => },
                                                { => },
                                                "passthrough",
                                                Cla_1()
                                            )
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        @Assert(schemeName ,"passthrough")
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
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
        var s = resolverState(address: list)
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


 class Cla_1 <:resolverClientConn{  // interface ClientConn
   public func updateState(state: resolverState): GrpcError{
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
    public func newAddress(_: ArrayList<Address>): Unit{}
    public func newServiceConfig(_: String): Unit{}

}