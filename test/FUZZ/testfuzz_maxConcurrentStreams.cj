//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/okio
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:  ../utils_test/build_data_common.cj

import secodeFuzz.*
from std import unittest.*
from std import unittest.testmacro.*
from std import collection.ArrayList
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


func call_fuzz(num:UInt32){
    var f1={a:ServerOptions => return ()}
    var serverOptions:ServerOption = FuncServerOption(f1) // class FuncServerOption <: ServerOption
    serverOptions = maxConcurrentStreams(num)
}

func unboundTest():Unit{
    var case_name = CString("Fuzz_maxConcurrentStreams")
    unsafe{
        DT_FUZZ_UInt32(0,100000,case_name,0,call_fuzz)
        case_name.free()
    }
}

main(){
    unboundTest()
    return
}
