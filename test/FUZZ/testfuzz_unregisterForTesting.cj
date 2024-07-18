//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:  ../utils_test/build_data_common.cj

import secodeFuzz.*
public import std.unittest.*
public import std.unittest.testmacro.*
public import std.collection.ArrayList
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
public import rpc4cj.resolver.manual.*
public import rpc4cj.resolver.dns.*


func call_fuzz(scheme:String){
   register(newBuilderWithScheme(scheme))  
   unregisterForTesting(scheme) //取消注册
   return
}

func unboundTest():Unit{
    var case_name = CString("Fuzz_unregisterForTesting")
    unsafe{
        DT_FUZZ_String(0,30000000,case_name,0,call_fuzz)
        case_name.free()
    }
}

main(){
    unboundTest()
    return
}