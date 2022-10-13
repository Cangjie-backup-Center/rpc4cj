
from grpc import grpc.*

var port: UInt16 = 0
main (){
    var req = HelloRequest.default()
    req.clone()
    var resp = HelloReply.default()
    resp.clone()
    req.name = "World"
    resp.message = "NULL"
    var name = req.name
    var con = dial("127.0.0.1:${port}")
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp.message}")
    println("result: Hello World")
    ()
}
