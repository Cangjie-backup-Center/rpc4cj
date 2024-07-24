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

/* public func new<K,V>(key: K, value: V): Attributes<K,V> where K <: Hashable & Equatable<K>, V <: Equatable<V> */

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var flag:Bool = false
    var structIns:Address = Address()
    // var attributes:Attributes<K,V> = Address()

    @TestCase
    func testResolver01():Unit{
        try{
            var _:Attributes<Int64,String> = new<Int64,String>(123,"asdas")
            var _:Attributes<Int16,UInt32> = new<Int16,UInt32>(-123,3265)
            var _:Attributes<Float16,Bool> = new<Float16,Bool>(23.125,3265 > 12)
            var _:Attributes<Rune,Cla_1> = new<Rune,Cla_1>(r'J',Cla_1(-69))
            var _:Attributes<Cla_1,String> = new<Cla_1,String>(Cla_1(-69),"Cla_1(-69)")
            var _:Attributes<Struct_1,Rune> = new<Struct_1,Rune>(Struct_1(-69),r'\u{20BB7}')
            var _:Attributes<Enum_1,Rune> = new<Enum_1,Rune>(Enum_1.Week(-69),r'\u{20BB7}')
        }catch(e1:Exception){
            returnCode = 1
        }
    }

    @TestCase
    func testNew02():Unit{
        var str_1 :String = """
                            hello cangjie::>
                            仓颉
                            """
        var str_2 :String = ##"你好::>仓颉
                            "##
        try{
            var _:Attributes<String,String> = new<String,String>(str_1 , str_2)
            var _:Attributes<Cla_1,Struct_1> = new<Cla_1,Struct_1>(Cla_1(-69),Struct_1(-69))
            var _:Attributes<String,Enum_1> = new<String,Enum_1>("${str_1}${str_2}" , Enum_1.Year)
            var _:Attributes<Enum_1,Cla_1> = new<Enum_1,Cla_1>(Enum_1.Week(-69),Cla_1(32))
        }catch(e2:Exception){
            returnCode = 2
        }

        @Assert(returnCode , 0)

    }
}

public class Cla_1 <:Hashable & Equatable<Cla_1>{
    public var x:Int64
    public Cla_1(para_1:Int64){
        this.x = para_1
    }
    public func hashCode():Int64{
        return Int64(x)
    }
    public operator func ==(right:Cla_1):Bool{
        return this.x == right.x
    }
    public operator func !=(_:Cla_1):Bool{
        return false
    }
}

public struct Struct_1 <:Hashable & Equatable<Struct_1>{
    public var x:Int64
    public Struct_1(para_1:Int64){
        this.x = para_1
    }
    public func hashCode():Int64{
        return Int64(x)
    }
    public operator func ==(right:Struct_1):Bool{
        return this.x == right.x
    }
    public operator func !=(_:Struct_1):Bool{
        return false
    }
}

public enum Enum_1 <:Hashable & Equatable<Enum_1>{
   |Year
   |Week(Int32)
    public func hashCode():Int64{
        return Int64(64)
    }
    public operator func ==(_:Enum_1):Bool{
        return true
    }
    public operator func !=(_:Enum_1):Bool{
        return false
    }
}
