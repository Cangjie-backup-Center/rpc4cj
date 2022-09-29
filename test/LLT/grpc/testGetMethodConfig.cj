from grpc import grpc.*

main (){
    var con = dial("0.0.0.0:50051")
    try {
        MethodConfig()
        RetryPolicy()
        con.GetMethodConfig("/helloworld.Greeter/SayHello")
        ()
    } catch(e: NoneValueException) {
        println("none method")
    }
}