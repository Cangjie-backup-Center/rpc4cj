// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import exceptions.*

main (){
    var err1: EOFError = EOFError()
    var err2: ErrUnexpectedEOF = ErrUnexpectedEOF()
    if (!err1.getError().equals("err code is [0], EOF")) {
        return 1
    }
    if (!err2.getError().equals("err code is [0], unexpected EOF")) {
        return 1
    }
    var err3: NewStreamError = NewStreamError()
    var err4: StreamError = StreamError()
    if (!err3.getError().equals("err code is [2], NewStreamError: err.getError()")) {
        return 1
    }
    if (!err4.getError().equals("stream error: stream ID = 0; errcode = 0")) {
        return 1
    }
    return 0
}