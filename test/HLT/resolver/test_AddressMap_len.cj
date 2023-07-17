//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf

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
from rpc4cj import attributes.*

/* 
public func newAddressMap(): AddressMap
public func set(addr: Address, value: String): Unit
public func delete(addr: Address): Unit
*/

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = -1
    var flag:Bool = false
    var structIns:Address = Address()
    var addressMap:AddressMap = newAddressMap() //空的AddressMap实例
    var len:Int64 = -1
    var str_1 :String = """
                            hello cangjie::>
                            仓颉
                            """
    var str_2 :String = ##"你好::>仓颉
                        "##

    @TestCase
    func testAddressMapLen01():Unit{
        len = addressMap.len()
        @Assert(len , 0)
        structIns.addr = "123"
        structIns.addrType = 23
        addressMap.set(structIns,"address ::> structIns")
        len = addressMap.len()
        @Assert(len ,1)
        var addr:(String, Bool) = addressMap.get(structIns)
        @Assert(addr[0] , "address ::> structIns")
        @Assert(addr[1] , true)

        addressMap.delete(structIns)
        len = addressMap.len()
        @Assert(len , 0)

    }

}

