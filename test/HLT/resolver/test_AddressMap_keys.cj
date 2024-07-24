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
public func keys(): ArrayList<Address>
public func delete(addr: Address): Unit
*/

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = -1
    var flag:Bool = false
    var structIns:Address = Address()
    var addressMap:AddressMap = newAddressMap() //空的AddressMap实例
    var addrList:ArrayList<Address> = ArrayList<Address>()
    var str_1 :String = """
                            hello cangjie::>
                            仓颉
                            """
    var str_2 :String = ##"你好::>仓颉
                        "##

    @TestCase
    func testAddressMapKeys01():Unit{
        addrList = addressMap.keys()
        @Assert(addrList.size , 0)
        structIns.addr = "123"
        structIns.addrType = 23
        addressMap.set(structIns,"address ::> structIns")
        var len:Int64 = addressMap.len()
        @Assert(len,1)
        addrList = addressMap.keys()
        @Assert(addrList[0].addr ,"123")
        @Assert(addrList.size ,len)

        addressMap.delete(structIns)
        addrList = addressMap.keys()
        @Assert(addrList.size ,0)

    }
}

