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
            var attributes_1:Attributes<Int64,String> = new<Int64,String>(123,"asdas")
            var attributes_2:Attributes<Int16,UInt32> = new<Int16,UInt32>(-123,3265)
            var attributes_3:Attributes<Float16,Bool> = new<Float16,Bool>(23.125,3265 > 12)
            var attributes_4:Attributes<Char,Cla_1> = new<Char,Cla_1>('J',Cla_1(-69))
            var attributes_5:Attributes<Cla_1,String> = new<Cla_1,String>(Cla_1(-69),"Cla_1(-69)")
            var attributes_6:Attributes<Struct_1,Char> = new<Struct_1,Char>(Struct_1(-69),'\u{20BB7}')
            var attributes_7:Attributes<Enum_1,Char> = new<Enum_1,Char>(Enum_1.Week(-69),'\u{20BB7}')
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
            var attributes_1:Attributes<String,String> = new<String,String>(str_1 , str_2)
            var attributes_2:Attributes<Cla_1,Struct_1> = new<Cla_1,Struct_1>(Cla_1(-69),Struct_1(-69))
            var attributes_3:Attributes<String,Enum_1> = new<String,Enum_1>("${str_1}${str_2}" , Enum_1.Year)
            var attributes_4:Attributes<Enum_1,Cla_1> = new<Enum_1,Cla_1>(Enum_1.Week(-69),Cla_1(32))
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
    public operator func !=(right:Cla_1):Bool{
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
    public operator func !=(right:Struct_1):Bool{
        return false
    }
}

public enum Enum_1 <:Hashable & Equatable<Enum_1>{
   |Year
   |Week(Int32)
    public func hashCode():Int64{
        return Int64(64)
    }
    public operator func ==(right:Enum_1):Bool{
        return true
    }
    public operator func !=(right:Enum_1):Bool{
        return false
    }
}
