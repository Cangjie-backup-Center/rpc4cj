// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from std import convert.*

main (){
    try {
        var a = Exponential()
        a.Backoff(6)
    } catch (e: NoneValueException) {
        println("None value")
    }
    var a = Exponential(DEFAULT_CONFIG)
    var res = a.Backoff(6)
    println(res.toString())
    res = a.Backoff(0)
    println(res.toString())
}