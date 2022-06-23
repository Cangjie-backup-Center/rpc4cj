package grpc

from std import collection.*

from protobuf import protobuf.*

class BaseCodec {
    public func marshal(m: Any): ArrayList<Byte> {
        if (m is MessageLite){
            return Proto.marshal((m as MessageLite).getOrThrow())
        } else {
            throw Exception("failed to marshal, message is not proto Message")
        }
        return ArrayList<Byte>()
    }
}