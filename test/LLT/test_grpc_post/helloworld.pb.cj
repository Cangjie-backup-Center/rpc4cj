from std import collection.*
from protobuf import protobuf.*

public class HelloRequest <: MessageLite {
    static let m_once = Once()
    static var s_unpackers = s_initHashMapTagUnpacker
    static var s_names = s_initHashMapTagString
    static var s_nameTags = s_initHashMapStringTag

    static func s_init() {
        s_unpackers = HashMap<Tag, Unpacker>([
            (1, StringUnpacker.instance)
        ])

        s_names = HashMap<Tag, String>([
            (1, "name")
        ])

        s_nameTags = HashMap<String, Tag>([
            ("name", 1)
        ])
    }

    public init() {
        m_once.once(s_init)
        m_unpacker = s_unpackers
        m_names = s_names
        m_nameTags = s_nameTags
        m_proto2 = false
    }

    public func clone() { HelloRequest().m_fieldsClone(this) }

    public prop var name: String {
        get() { get(1) }
        set(v) { set(1, v) }
    }
}

extend HelloRequest <: MessageParser<HelloRequest> {
    public static func fromJson(src: JsonObject) { let m = HelloRequest(); m.unpack(src); m }
    public static func fromBytes(src: BytesReader) { let m = HelloRequest(); m.unpack(src); m }
}

public class HelloReply <: MessageLite {
    static let m_once = Once()
    static var s_unpackers = s_initHashMapTagUnpacker
    static var s_names = s_initHashMapTagString
    static var s_nameTags = s_initHashMapStringTag

    static func s_init() {
        s_unpackers = HashMap<Tag, Unpacker>([
            (1, StringUnpacker.instance)
        ])

        s_names = HashMap<Tag, String>([
            (1, "message")
        ])

        s_nameTags = HashMap<String, Tag>([
            ("message", 1)
        ])
    }

    public init() {
        m_once.once(s_init)
        m_unpacker = s_unpackers
        m_names = s_names
        m_nameTags = s_nameTags
        m_proto2 = false
    }

    public func clone() { HelloReply().m_fieldsClone(this) }

    public prop var message: String {
        get() { get(1) }
        set(v) { set(1, v) }
    }
}

extend HelloReply <: MessageParser<HelloReply> {
    public static func fromJson(src: JsonObject) { let m = HelloReply(); m.unpack(src); m }
    public static func fromBytes(src: BytesReader) { let m = HelloReply(); m.unpack(src); m }
}
