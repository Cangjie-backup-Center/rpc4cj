from grpc import grpc.*
from grpc import transport.*

main() {
    var stream = Stream(method:"test")
    stream.getTrailer()
    stream.getContentSubtype()
    if (stream.getMethod() != "test") {
        return 1
    }
    stream.getStatus()
    stream.swapState(1)
    if (stream.getRecvCompress() == "1") {
        return 1
    }
    return 0
}