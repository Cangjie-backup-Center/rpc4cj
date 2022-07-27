from std import collection.*
from protobuf import protobuf.*

public class HelloRequest <: MessageLite {
    private static let m_accessors = HashMap<Tag, Accessor>([
        (1, StringAccessor.getInstance())
    ])
    protected func getAccessors() { m_accessors }

    private static let m_names = HashMap<Tag, String>([
        (1, "name")
    ])
    protected func getNames() { m_names }

    public func clone() { let rv = HelloRequest(); rv.m_fields = m_fieldsClone(); rv }
    protected override func m_proto2() { false }

    public prop var name: String {
        get() { get<String>(1) }
        set(v) { set(1, v) }
    }
}

extend HelloRequest <: Default<HelloRequest> {
    public static func default() { HelloRequest() }
}

public class HelloReply <: MessageLite {
    private static let m_accessors = HashMap<Tag, Accessor>([
        (1, StringAccessor.getInstance())
    ])
    protected func getAccessors() { m_accessors }

    private static let m_names = HashMap<Tag, String>([
        (1, "message")
    ])
    protected func getNames() { m_names }

    public func clone() { let rv = HelloReply(); rv.m_fields = m_fieldsClone(); rv }
    protected override func m_proto2() { false }

    public prop var message: String {
        get() { get<String>(1) }
        set(v) { set(1, v) }
    }
}

extend HelloReply <: Default<HelloReply> {
    public static func default() { HelloReply() }
}
