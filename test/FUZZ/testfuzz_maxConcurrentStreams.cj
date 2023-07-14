//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:  ../utils_test/build_data_common.cj

import secodeFuzz.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.ArrayList
from std import io.*
from std import socket.*
from rpc4cj import buffer.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from rpc4cj import http2.frame.*
from rpc4cj import http2.hpack.*
from rpc4cj import http2.buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from std import collection.*


func call_fuzz(num:UInt32){
    var f1={a:ServerOptions => return ()}
    var serverOptions:ServerOption = FuncServerOption(f1) // class FuncServerOption <: ServerOption
    serverOptions = maxConcurrentStreams(num)
    return
}

func unboundTest():Unit{
    var case_name = CString("Fuzz_maxConcurrentStreams")
    unsafe{
        DT_FUZZ_UInt32(0,30000000,case_name,0,call_fuzz)
        case_name.free()
    }
}

main(){
    unboundTest()
    return
}
