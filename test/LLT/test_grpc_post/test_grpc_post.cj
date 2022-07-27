from grpc import grpc.*
main (){
    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("192.168.245.129:50051")
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp}")
    println("result: {\"message\": \"Hello World\"}")
}
