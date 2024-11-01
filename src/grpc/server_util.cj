/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */

/**
 * @file
 * The file declars the MethodDesc class and ServiceDesc class and MethodInfo class and ServiceInfo class.
 */
package rpc4cj.grpc


let ErrCodeInternal: UInt32 = 0x2

let defaultServerMaxReceiveMessageSize: Int64 = 1024 * 1024 * 4
let defaultServerMaxSendMessageSize: Int64 = Int64(Int32.Max)
let defaultWriteBufSize: Int64 = 32 * 1024
let defaultReadBufSize: Int64 = 32 * 1024

let DEFAULT_ANY: Any = 0

let listenerAddressForServeHTTP: String = "listenerAddressForServeHTTP"


/**
 * Represents the method specification of the RPC service.
 * @author lipei
 * @since 0.32.5
 */
public class MethodDesc {
    public var methodName: String
    public var handler: (Context, MessageLite, (MessageLite) -> GrpcError, ?UnaryServerInterceptor) -> (MessageLite, GrpcError)

    /**
     * The Function is init constructor
     *
     * @param methodName of String, and the Default value is ""
     * @param handler of (Any,(Any)->GrpcError,?UnaryServerInterceptor)->(Any,GrpcError)
     * @since 0.32.5
     */
    public init(methodName!: String = "",
                handler!: (Context, MessageLite, (MessageLite) -> GrpcError, ?UnaryServerInterceptor) -> (MessageLite, GrpcError)) {
        this.methodName = methodName
        this.handler = handler
    }
}

/**
 * Represents the specification of an RPC service.
 * @author lipei
 * @since 0.32.5
 */
public class ServiceDesc {
    public var serviceName: String = ""

    /*
     * Pointer to the service interface.
     * It is used to check whether the implementation provided by the user meets the interface requirements.
     */
    public var handlerType: Any
    public var methods: Array<MethodDesc>
    public var streams: Array<StreamDesc>
    public var metadata: Any

    /**
     * The Function is init constructor
     *
     * @param serviceName of String, and the Default value is ""
     * @param handlerType of Any
     * @param methods of Array<MethodDesc>, and the Default value is Array<MethodDesc>()
     * @param streams of Array<StreamDesc>, and the Default value is Array<StreamDesc>()
     * @param metadata of Any
     * @since 0.32.5
     */
    public init(serviceName!: String = "",
                handlerType!: Any,
                methods!: Array<MethodDesc> = Array<MethodDesc>(),
                streams!: Array<StreamDesc> = Array<StreamDesc>(),
                metadata!: Any){
        this.serviceName = serviceName
        this.handlerType = handlerType
        this.methods = methods
        this.streams = streams
        this.metadata = metadata
    }
}

/**
 * Contains information about RPC, including its method name and type.
 * @author lipei
 * @since 0.32.5
 */
public class MethodInfo {
    //The name is only the method name and does not contain the service name or package rpc4cj.name.
    public var name: String

    //Indicates whether RPC is client streaming RPC.
    public var isClientStream: Bool

    //Indicates whether RPC is server streaming RPC.
    public var isServerStream: Bool

    /**
     * The Function is init constructor
     *
     * @param name of String, and the Default value is ""
     * @param isClientStream of Bool, and the Default value is false
     * @param isServerStream of Bool, and the Default value is false
     * @since 0.32.5
     */
    public init(name!: String = "", isClientStream!: Bool = false, isServerStream!: Bool = false) {
        this.name = name
        this.isClientStream = isClientStream
        this.isServerStream = isServerStream
    }
}

/**
 * Contains the service's unary RPC method information, streaming RPC method information, and metadata.
 * @author lipei
 * @since 0.32.5
 */
public class ServiceInfo {
    public var methods: Array<MethodInfo>

    //Metadata is the metadata specified in ServiceDesc when registering a service.
    public var metadata: Any

    /**
     * The Function is init constructor
     *
     * @param methods of Array<MethodInfo>, and the Default value is Array<MethodInfo>()
     * @param metadata of Any
     * @since 0.32.5
     */
    public init(methods!: Array<MethodInfo> = Array<MethodInfo>(), metadata!: Any) {
        this.methods = methods
        this.metadata = metadata
    }
}

/*
 * Package information about the service.
 * It is very similar to ServiceDesc and is built for internal purposes.
 */
public class ServiceInfoInside {

    //Contains implementations of methods in this service.
    protected var serviceImpl: MessageLite
    protected var methods: HashMap<String, MethodDesc>
    protected var streams: HashMap<String, StreamDesc>
    protected var mdata: Any
    protected var isNone: Bool = false

    public init(serviceImpl!: MessageLite = C_DEFAULT_MESSAGELITE,
            methods!: HashMap<String, MethodDesc> = HashMap<String, MethodDesc>(),
            streams!: HashMap<String, StreamDesc> = HashMap<String, StreamDesc>(),
            mdata!: Any = DEFAULT_ANY,
            isNone!: Bool = false){
        this.serviceImpl = serviceImpl
        this.methods = methods
        this.streams = streams
        this.mdata = mdata
        this.isNone = isNone
    }

    public func isNull(): Bool {
        return this.isNone
    }
}


public class State {
    protected var index: Int64 = 0
    protected var nextUnary: (Any) -> (MessageLite, GrpcError) = defaultAnyToAnyAndGrpcError
    protected var nextStream: (Any, ServerStream) -> (GrpcError) = defaultAnyAndServerStreamToGrpcError

    public init(){}

    public init(index: Int64, nextUnary: (Any) -> (MessageLite, GrpcError), nextStream: (Any, ServerStream) -> (GrpcError)){
        this.index = index
        this.nextUnary = nextUnary
        this.nextStream = nextStream
    }
}

public class ServerWorkerData {
    protected var st: ServerTransport
    protected var stream: Stream

    public init(st: ServerTransport, stream: Stream){
        this.st = st
        this.stream = stream
    }

    public func close(): Unit {
        this.st.close()
    }
}

