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
    func testAddressMapSet01():Unit{
        try{
            addressMap.set(structIns,"${str_1}:>${str_2}")
        }catch(e1:Exception){
            returnCode = 0
            @Assert(e1.toString() , "Exception: Address addr is empty")
        }
    }

    @TestCase
    func testAddressMapSet02():Unit{
        var addr2 = Address()
        structIns.addr = "123"
        structIns.addrType = 23
        // structIns.attributes = attributes.new<Int64,String>(123,"asdas")
        addr2.addrType = 23
        addr2.attributes = attributes.new<Int64,String>(123,"asdas")
        addr2.addr = "123"
        try{
            addressMap.set(structIns,"${str_1}:>${str_2}")
        }catch(e2:Exception){
            returnCode = 2
        }

        try{
            addressMap.set(addr2,"${str_1}:>${str_2}")
        }catch(e3:Exception){
            returnCode = 3
        }

        @Assert(returnCode , 0)

    }

    @TestCase
    func testAddressMapSet03():Unit{
        structIns.addr = "123"
        try{
            addressMap.set(structIns,"${str_1}:>${str_2}")
        }catch(e2:Exception){
            returnCode = 4
        }

        try{
            addressMap.set(structIns,"test set address") //重复对同一个addr设置value,值覆盖
        }catch(e3:Exception){
            returnCode = 5
        }
        var addr:(String, Bool) = addressMap.get(structIns)
        @Assert(addr[0] , "test set address")
        @Assert(addr[1] , true)

        @Assert(returnCode , 0)

    }
}
