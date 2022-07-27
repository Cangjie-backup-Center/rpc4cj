from grpc import grpc.*
main (){
    var req = HelloRequest.default()
    req.clone()
    var resp = HelloReply.default()
    resp.clone()
    req.name = "World"
    resp.message = "NULL"
    var name = req.name
    var con = dial("192.168.245.129:50051")
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp.message}")
    println("result: Hello World")
    ()
}
