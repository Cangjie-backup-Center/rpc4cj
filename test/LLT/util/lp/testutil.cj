// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
public import rpc4cj.util.*

main (){
    Peer()
    isOn()
    ServerParameters()
    return 0
}