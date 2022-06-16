package grpc

from protobuf import protobuf.*

class Proto {
    public static func marshal(m: MessageLite): Array<Byte> {
        return m.toString().toUtf8Array()
    }
}