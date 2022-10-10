from std import collection.*
from protobuf import protobuf.*
from protobuf import grpc.*

public class HelloRequest <: MessageLite {
    private static let s_once = s_newOnce()
    private static var s_unpackers = s_initHashMapTagUnpacker
    private static var s_names = s_initHashMapTagString
    private static var s_nameTags = s_initHashMapStringTag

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
        s_once.once(s_init)
        m_unpacker = s_unpackers
        m_names = s_names
        m_nameTags = s_nameTags
        m_proto2 = false
    }

    public func clone() { HelloRequest().m_fieldsClone(this) }

    public prop var name: String {
        get( ) { get(1) }
        set(v) { set(1, v) }
    }
}

extend HelloRequest <: MessageParser<HelloRequest> {
    public static func fromJson(src: JsonObject) { let m = HelloRequest(); m.unpack(src); m }
    public static func fromBytes(src: BytesReader) { let m = HelloRequest(); m.unpack(src); m }
    public static func fromJson(src: JsonReader) { fromJson(src.readObject()) }
    public static func fromJson(src: String) { fromJson(JsonStringReader(src).readObject()) }
    public static func fromBytes(src: Collection<Byte>) { fromBytes(SimpleReader(src)) }
}

public class HelloReply <: MessageLite {
    private static let s_once = s_newOnce()
    private static var s_unpackers = s_initHashMapTagUnpacker
    private static var s_names = s_initHashMapTagString
    private static var s_nameTags = s_initHashMapStringTag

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
        s_once.once(s_init)
        m_unpacker = s_unpackers
        m_names = s_names
        m_nameTags = s_nameTags
        m_proto2 = false
    }

    public func clone() { HelloReply().m_fieldsClone(this) }

    public prop var message: String {
        get( ) { get(1) }
        set(v) { set(1, v) }
    }
}

extend HelloReply <: MessageParser<HelloReply> {
    public static func fromJson(src: JsonObject) { let m = HelloReply(); m.unpack(src); m }
    public static func fromBytes(src: BytesReader) { let m = HelloReply(); m.unpack(src); m }
    public static func fromJson(src: JsonReader) { fromJson(src.readObject()) }
    public static func fromJson(src: String) { fromJson(JsonStringReader(src).readObject()) }
    public static func fromBytes(src: Collection<Byte>) { fromBytes(SimpleReader(src)) }
}

public abstract class GreeterService <: Service {
    protected init() { super("helloworld.Greeter") }
    protected func m_dispatch(fn: String, sess: SocketSession) {
        match (fn) {
            case "SayHello" => let req = HelloRequest(); getRequest(sess, req); setResponse(sess, sayHello(req))
            case _ => m_refused(sess)
        }
    }

    protected func sayHello(req: HelloRequest): (HelloReply, Status)
}

public class GreeterClient <: Stub {
    public init(chan: Channel) { super(chan, "helloworld.Greeter") }

    public func sayHello(ctx: Context, req: HelloRequest, resp: HelloReply) {
        sendRequest("SayHello", ctx, req, resp)
    }
    public func sayHello(ctx: Context, req: HelloRequest) {
        let resp = HelloReply(); (resp, sendRequest("SayHello", ctx, req, resp))
    }
}
