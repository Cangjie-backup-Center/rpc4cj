// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import std.socket.*

main (){
    let st: ServerTransport = ServerHandlerTransport()
    let ss: ServerStream = ServerStream(stss: st)
    try {
        let hy: HelloReply = HelloReply()
        hy.message = "测试server端-20220928......！"

        ss.recvMsg(hy)

    } catch(e: Exception) {
        println("不进行实际发送")
        return 0
    }

    return 0
}