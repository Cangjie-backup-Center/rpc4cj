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
public func get(addr: Address): (String, Bool)
*/

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = -1
    var flag:Bool = false
    var structIns:Address = Address()
    var addressMap:AddressMap = newAddressMap() //空的AddressMap实例
    var str_1 :String = """
                            hello cangjie::>
                            仓颉
                            """
    var str_2 :String = ##"你好::>仓颉
                        "##

    @TestCase
    func testAddressMapGet01():Unit{
        var flag: Int16 = -1
        structIns.addr = "123"
        structIns.addrType = 23
        structIns.attributes = attributes.new<Int64,String>(123,"asdas")
        try{
            addressMap.set(structIns,"") // set的value为空
        }catch(e1:Exception){
            returnCode = 1
        }
        if(returnCode != 1){
            flag = 0
        }
        var addr:(String, Bool) = addressMap.get(structIns)
        @Assert(addr[0] , "")
        @Assert(addr[1] , true)
        @Assert(flag , 0)

    }

    @TestCase
    func testAddressMapGet02():Unit{
        var addr2 = Address()
        try{
            var addr:(String, Bool) = addressMap.get(addr2) // addr在源map集中不存在
        }catch(e2:Exception){
            @Assert(e2.toString().contains("NoneValueException") , true)
            returnCode = 0
        }

        @Assert(returnCode , 0)
    }

}

