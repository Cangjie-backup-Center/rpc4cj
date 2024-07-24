// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*

main (){
    var dia = DialOptions()
    var failntd = failOnNonTempDialError(true)
    failntd.apply(dia)
    var wt = withAuthority("test")
    wt.apply(dia)
    var wiw = withInitialWindowSize(12)
    wiw.apply(dia)
    println("true")
    ()
}