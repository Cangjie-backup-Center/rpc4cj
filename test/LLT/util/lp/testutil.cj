// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
from grpc import util.*

main (){
    var peer: Peer = Peer()
    isOn()
    var peer2: ServerParameters = ServerParameters()
    return 0
}