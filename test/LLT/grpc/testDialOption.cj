// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import util.*

main (){
    var dia = DialOptions()
    var wb = withReadBufferSize(1)
    wb.apply(dia)
    var wic = withInitialConnWindowSize(3)
    wic.apply(dia)
    var wmm = withMaxMsgSize(4)
    wmm.apply(dia)
    var wc = withCodec(BaseCodec())
    wc.apply(dia)
    println("true")
}


