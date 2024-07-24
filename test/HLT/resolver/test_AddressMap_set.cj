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
        // structIns.attributes = new<Int64,String>(123,"asdas")
        addr2.addrType = 23
        addr2.attributes = new<Int64,String>(123,"asdas")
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
