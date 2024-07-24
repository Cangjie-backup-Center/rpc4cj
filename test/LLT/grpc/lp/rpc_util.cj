// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.time.*

main (){

    let hy: HelloReply = HelloReply()
    hy.message = "server-20220929......123456789！"
    prepareMsg(hy, BaseCodec(), false)

    return 0
}