from grpc import grpc.*

main (){
    var con = dial("192.168.245.129:50051")
    con.close()
    if (con.getState() == ConState.SHUTDOWN) {
        println(true)
    }
    println(false)
}