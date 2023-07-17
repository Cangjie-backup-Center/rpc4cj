//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   ../utils_test/build_data_common.cj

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
