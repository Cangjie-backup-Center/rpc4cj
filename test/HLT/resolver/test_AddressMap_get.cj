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
public import protobuf.*
public import std.collection.*
public import rpc4cj.resolver.*
public import rpc4cj.attributes.*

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
        structIns.attributes = new<Int64,String>(123,"asdas")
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
            addressMap.get(addr2) // addr在源map集中不存在
        }catch(e2:Exception){
            @Assert(e2.toString().contains("NoneValueException") , true)
            returnCode = 0
        }

        @Assert(returnCode , 0)
    }

}

