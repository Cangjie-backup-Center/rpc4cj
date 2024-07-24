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

/* 
public func setDefaultScheme(scheme: String)：Unit
public func getDefaultScheme(): String
 */
 
@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0
    var defaultScheme: String = ""
    var schemeName: String = ""

    var str_1 :String = """
                            hello cangjie::>
                            仓颉
                            """
    var str_2 :String = ##"你好::>仓颉
                        "##

    @TestCase
    func testGetDefaultScheme01():Unit{
        var r:ManualResolver = newBuilderWithScheme("test")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()

        defaultScheme = getDefaultScheme() //默认为passthrough
        @Assert(defaultScheme ,"passthrough")
        schemeName = "dns"
        setDefaultScheme(schemeName)
        defaultScheme = getDefaultScheme() //默认为dns
        @Assert(defaultScheme ,"dns")

        schemeName = "test 小高同学【；》\u{20BB7}"
        setDefaultScheme(schemeName)
        defaultScheme = getDefaultScheme() 
        @Assert(defaultScheme ,schemeName)

        schemeName = "${str_1}:>${str_2}"
        setDefaultScheme(schemeName)
        defaultScheme = getDefaultScheme() 
        @Assert(defaultScheme ,schemeName)

        schemeName = """
                     """
        setDefaultScheme(schemeName)
        defaultScheme = getDefaultScheme() 
        @Assert(defaultScheme ,schemeName)

    }

}
