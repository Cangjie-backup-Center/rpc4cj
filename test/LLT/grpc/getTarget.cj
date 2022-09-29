from grpc import grpc.*
main (){
    var con = dial("192.168.245.129:50051")
    var target = con.getTarget()
    println("result: ${target}")
    println("result: 192.168.245.129:50051")
}
