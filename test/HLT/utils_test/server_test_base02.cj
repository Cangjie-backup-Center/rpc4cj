public class HelloRequest <: Message & TypedMessage<HelloRequest> {
    public var name = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!name.isEmpty()) { i_tmp += 1 + binSize(name) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        name.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        name = ""
        unknownFields.clear()
    }

    public func clone(): HelloRequest {
        let i_tmp = HelloRequest()
        i_tmp.name = name
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => name = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!name.isEmpty()) { out.append(10); out.packBin(name) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!name.isEmpty()) { i_tmp.append("name", name) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloRequest(); i_tmp.unpacki(src); i_tmp }
}

public class HelloReply <: Message & TypedMessage<HelloReply> {
    public var message = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!message.isEmpty()) { i_tmp += 1 + binSize(message) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        message.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        message = ""
        unknownFields.clear()
    }

    public func clone(): HelloReply {
        let i_tmp = HelloReply()
        i_tmp.message = message
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => message = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!message.isEmpty()) { out.append(10); out.packBin(message) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!message.isEmpty()) { i_tmp.append("message", message) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloReply() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloReply(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloReply(); i_tmp.unpacki(src); i_tmp }
}


//server端
public abstract class GreeterServer <: Message {
	func SayHello(hr: HelloRequest): (HelloReply, GrpcError)
	func SayHello02(hr: HelloRequest): (HelloReply, GrpcError)
	func mustEmbedUnimplementedGreeterServer(): Unit

    public prop let size: Int64 {
        get(){ 0 }
    }
    public func clone() { this }
    public func clear(): Unit {}
    public func isEmpty(): Bool { false }
    public func unpacki(src: BytesReader): Unit {}
    public func packi(out: BytesWriter): Unit {}

    public func toString(): String { return "" }

}

class UnimplementedGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello not implemented"))
	}

	public func SayHello02(hr: HelloRequest): (HelloReply, GrpcError) {
		return (HelloReply(), GrpcError(Unimplemented, "method SayHello02 not implemented"))
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

interface UnsafeGreeterServer {
	func mustEmbedUnimplementedGreeterServer(): Unit
}


func Greeter_SayHello_Handler(srv: Message, dec: (Message) -> GrpcError, interceptor: ?UnaryServerInterceptor): (Message, GrpcError) {
	let inhr: HelloRequest = HelloRequest()

	var err: GrpcError = dec(inhr) // **
	if (!err.isNull()) {
		return (inhr, err)
	}
	match(interceptor){
		case Some(v) =>
				let info: UnaryServerInfo = UnaryServerInfo(
					server:     srv,
					fullMethod: "/helloworld.Greeter/SayHello"
				)
				inhr.name = "dec(inhr)解析到的HelloRequest是空的?-----000"
				func handlercs(req: Any): (Any, GrpcError) {
					return (srv as (GreeterServer)).getOrThrow().SayHello((req as HelloRequest).getOrThrow())
				}
				return v.f(inhr, info, UnaryHandler(handlercs))
		case None =>
				return (srv as (GreeterServer)).getOrThrow().SayHello(inhr)
	}
}


func Greeter_SayHello02_Handler(srv: Message, dec: (Message) -> GrpcError, interceptor: ?UnaryServerInterceptor): (Message, GrpcError) {
	let inhr: HelloRequest = HelloRequest()

	var err: GrpcError = dec(inhr)
	if (!err.isNull()) {
		return (inhr, err)
	}
	match(interceptor){
		case Some(v) =>
				let info: UnaryServerInfo = UnaryServerInfo(
					server:     srv,
					fullMethod: "/helloworld.Greeter02/SayHello02"
				)
				inhr.name = "dec(inhr)解析到的HelloRequest是空的?-----000"
				func handlercs(req: Any): (Any, GrpcError) {
					return (srv as (GreeterServer)).getOrThrow().SayHello((req as HelloRequest).getOrThrow())
				}
				return v.f(inhr, info, UnaryHandler(handlercs))
		case None =>
				return (srv as (GreeterServer)).getOrThrow().SayHello02(inhr)

	}
}

public func defaultAnyAndServerStreamToGrpcError(any: Any, ss: ServerStream): GrpcError {
    if (any is HelloRequest) {
        let hy: HelloRequest = (any as HelloRequest).getOrThrow()
    } else if (any is HelloReply) {
		let hy: HelloReply = (any as HelloReply).getOrThrow()
	}

	let hr: HelloRequest = HelloRequest()
	hr.name = "测试processStreamingRPC--20221012! 仓颉666--01234567899876543210"
	ss.sendMsg(hr)
	return NULL_ERR
}

public var Greeter_ServiceDesc :ServiceDesc= ServiceDesc(
	serviceName: "helloworld.Greeter",
	handlerType: -1,
	methods: [MethodDesc(methodName: "SayHello", handler:  Greeter_SayHello_Handler)],
	metadata: "./helloworld.proto"
)

public var Greeter_ServiceDesc02 :ServiceDesc= ServiceDesc(
	serviceName: "helloworld.Greeter02",
	handlerType: -1,
	methods: [MethodDesc(methodName: "SayHello02", handler:  Greeter_SayHello02_Handler)],
	metadata: "./helloworld.proto"
)

func registerGreeterServer(server: Server, srv: Message) {
	server.registerService(Greeter_ServiceDesc, srv)
}

