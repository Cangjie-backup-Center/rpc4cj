from grpc import grpc.*
from grpc import transport.*

main() {
    ServerConfig()
    var stream = Stream()
    var recv = RecvMsg()
    var arr = Array<Byte>(10, item:0)
    stream.isNull()
    stream.read(arr)
    stream.write(recv)
    if (stream.length != -1) {
        return 1
    }
    return 0
}