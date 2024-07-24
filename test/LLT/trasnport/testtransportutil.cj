// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*

main() {
    ServerConfig()
    var stream = Stream()
    var recv = RecvMsg()
    var arr = Array<Byte>(10, item:0)
    stream.isNull()
    stream.write(Array<Byte>([98, 99, 100, 98, 99, 100, 98, 99, 100, 98, 99, 100]))
    stream.read(arr)
    stream.write(recv)
    if (stream.length != -1) {
        return 1
    }
    return 0
}