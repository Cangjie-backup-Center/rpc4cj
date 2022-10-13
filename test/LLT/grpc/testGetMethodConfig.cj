// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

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