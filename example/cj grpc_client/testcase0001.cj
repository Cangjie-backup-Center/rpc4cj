// EXEC: cjc %import-path %L %l %f --import-path /home/chen/gitee/http2/build -l http2_common -l http2_http -l http2_proto -l http2_frame -l http2_buffer --import-path /home/chen/gitee/grpc -L /home/chen/gitee/grpc/profobuf -l protobuf-cj /home/chen/gitee/grpc/test/LLT/0001/helloworld_pb.cj
// EXEC: ./main
from grpc import grpc.*
main (){
    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "测试测试test12344"
    var con = dial("192.168.245.129:50051")
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp.message}")
}
