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


@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var flag:Bool = false
    var structIns:Address = Address()

    @TestCase
    func testResolver01():Unit{
        flag = structIns.equal(Address())
        @Assert(flag , true)
    }

    @TestCase
    func testResolver02():Unit{
        var addr2 = Address()
        structIns.addr = "123"
        structIns.addrType = 23
        structIns.attributes = new<Int64,String>(123,"asdas")
        addr2.addrType = 23
        addr2.attributes = new<Int64,String>(123,"asdas")
        addr2.addr = "123"
        if(!structIns.equal(addr2)) {
            returnCode = 1
        }
        addr2.attributes = new<Int64,String>(0,"")
        if(!structIns.equal(addr2)) {
            returnCode = 0
        }
        @Assert(returnCode , 0)

    }
}
