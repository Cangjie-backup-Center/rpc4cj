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
public func get(addr: Address): (String, Bool)
public func delete(addr: Address): Unit
*/

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = -1
    var flag:Bool = false
    var structIns:Address = Address()
    var addressMap:AddressMap = newAddressMap() //空的AddressMap实例
    var addr:(String, Bool) = ("",false)
    var str_1 :String = """
                            hello cangjie::>
                            仓颉
                            """
    var str_2 :String = ##"你好::>仓颉
                        "##

    @TestCase
    func testAddressMapDelete01():Unit{
        var flag: Int16 = -1
        structIns.addr = "123"
        structIns.addrType = 23
        structIns.attributes = attributes.new<Int64,String>(123,"asdas")
        addressMap.set(structIns,"address ::> structIns")
        var addr:(String, Bool) = addressMap.get(structIns)
        @Assert(addr[0] , "address ::> structIns")
        @Assert(addr[1] , true)

        addressMap.delete(structIns)
        var len:Int64 = addressMap.len()
        @Assert(len , 0)

        try{
            var addr_2:(String, Bool) = addressMap.get(structIns) 
        }catch(e1:Exception){
            @Assert(e1.toString().contains("NoneValueException") , true)
            returnCode = 0
        }

        try{
            addressMap.delete(structIns) //structIns已被删除，预期抛出异常
        }catch(e2:Exception){
            // println("e2:>> ${e2}")
            if(!(e2.toString().contains("NoneValueException"))){
                returnCode = 1
            }
        }
        @Assert(returnCode , 0)

    }

    @TestCase
    func testAddressMapDelete02():Unit{
        var addr2 = Address()
        try{
            addressMap.delete(addr2) // addr2在源map集中不存在
        }catch(e3:Exception){
            println("e3:>> ${e3}")
            if(e3.toString().contains("NoneValueException")){
                returnCode = 0
            }
        }
        @Assert(returnCode , 0)
    }

}

