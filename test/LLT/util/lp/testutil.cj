// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
from rpc4cj import util.*

main (){
    Peer()
    isOn()
    ServerParameters()
    return 0
}