
from grpc import grpc.*

var port: UInt16 = 0
main (){
    var req = HelloRequest()
    var resp = HelloReply()
    req.name = "World"
    var con = dial("127.0.0.1:${port}")
    con.invoke("/helloworld.Greeter/SayHello", req, resp)
    println("result: ${resp}")
    println("result: {\"message\": \"Hello World\"}")
}
