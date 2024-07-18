// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*

main (){
    var dia = DialOptions()
    var bof = BackoffConfig()
    var wbc = withBackoffConfig(bof)
    wbc.apply(dia)
    println(true)
}