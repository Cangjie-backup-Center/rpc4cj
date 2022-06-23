package grpc

from protobuf import protobuf.*
from std import collection.*

class Proto {
    public static func marshal(m: MessageLite): ArrayList<Byte> {
        var q = ArrayList<Byte>()
        m.pack(q)
        return q
    }
}