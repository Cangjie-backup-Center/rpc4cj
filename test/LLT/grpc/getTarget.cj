// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
main (){
    var con = dial("192.168.245.129:50051")
    var target = con.getTarget()
    println("result: ${target}")
    println("result: 192.168.245.129:50051")
}
