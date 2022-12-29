//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf

from std import io.*
from std import socket.*
from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from http2 import frame.*
from http2 import hpack.*
from http2 import buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*
from grpc import resolver.*
from grpc import attributes.*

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

