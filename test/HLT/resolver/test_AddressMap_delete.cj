//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf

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

public import std.collection.*
public import rpc4cj.resolver.*
public import rpc4cj.attributes.*

public import protobuf.*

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
        structIns.addr = "123"
        structIns.addrType = 23
        structIns.attributes = new<Int64,String>(123,"asdas")
        addressMap.set(structIns,"address ::> structIns")
        var addr:(String, Bool) = addressMap.get(structIns)
        @Assert(addr[0] , "address ::> structIns")
        @Assert(addr[1] , true)

        addressMap.delete(structIns)
        var len:Int64 = addressMap.len()
        @Assert(len , 0)

        try{
            var _:(String, Bool) = addressMap.get(structIns) 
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

