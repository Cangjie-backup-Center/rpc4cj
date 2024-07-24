/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the interface RPCStats and its implementation class, interface ConnStats and its implementation class.
 */
package rpc4cj.transport

/**
 * The interface is RPCStats
 * @author lipei
 * @since 0.32.5
 */
public interface RPCStats {

    func isRPCStats(): Unit

    /*
     * Indicates whether the statistics are from the client.
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    func isClient(): Bool
}

/**
 * Begin contains statistics at the start of an RPC attempt.
 * FailFast is only valid when starting from the client.
 * @author lipei
 * @since 0.32.5
 */
public class Begin <: RPCStats {

    //If this Begin comes from the client, the client is true.
    public var client: Bool = false

    //Is the time the RPC attempt started.
    public var beginTime: DateTime = DateTime.now()

    public var failFast: Bool = false

    //Indicates whether RPC is client streaming RPC.
    public var isClientStream: Bool = false

    //Indicates whether RPC is server streaming RPC.
    public var isServerStream: Bool = false

    //Indicates whether this attempt was initiated by transparently retrying previous attempts.
    public var isTransparentRetryAttempt: Bool = false

    /**
     * The Function is init constructor
     *
     * @param client of Bool, and the Default value is false
     * @param beginTime of Time, and the Default value is Time.now()
     * @param failFast of Bool, and the Default value is false
     * @param isClientStream of Bool, and the Default value is false
     * @param isServerStream of Bool, and the Default value is false
     * @param isTransparentRetryAttempt of Bool, and the Default value is false
     * @since 0.32.5
     */
    public init(client!: Bool = false,
                beginTime!: DateTime = DateTime.now(),
                failFast!: Bool = false,
                isClientStream!: Bool = false,
                isServerStream!: Bool = false,
                isTransparentRetryAttempt!: Bool = false){
        this.client = client
        this.beginTime = beginTime
        this.failFast = failFast
        this.isClientStream = isClientStream
        this.isServerStream = isServerStream
        this.isTransparentRetryAttempt = isTransparentRetryAttempt
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool { return this.client }

    public func isRPCStats(): Unit {}
}

/**
 * Contains information about the incoming payload.
 * @author lipei
 * @since 0.32.5
 */
public class InPayload <: RPCStats {
    public var client: Bool = false

    //The payload is the original type of payload.
    public var payload: Any
    //The data is a serialized message payload.
    public var data: Array<UInt8> = EMPTY_ARRAY_UINT8

    //Length is the length of uncompressed data.
    public var length: Int64 = 0
    //The length of the data on the wire (compression, signature, encryption).
    public var wireLength: Int64 = 0

    //The time the payload was received.
    public var recvTime: DateTime = DateTime.now()

    /**
     * The Function is init constructor
     *
     * @param client of Bool, and the Default value is false
     * @param payload of Any
     * @param data of Array<UInt8>, and the Default value is EMPTY_ARRAY_UINT8
     * @param length of Int64, and the Default value is 0
     * @param wireLength of Int64, and the Default value is 0
     * @param recvTime of Time, and the Default value is Time.now()
     * @since 0.32.5
     */
    public init(client!: Bool = false,
                payload!: Any,
                data!: Array<UInt8> = EMPTY_ARRAY_UINT8,
                length!: Int64 = 0,
                wireLength!: Int64 = 0,
                recvTime!: DateTime = DateTime.now()){
        this.client = client
        this.payload = payload
        this.data = data
        this.length = length
        this.wireLength = wireLength
        this.recvTime = recvTime
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool { return this.client }

    public func isRPCStats() {}
}

/**
 * Contains statistics when headers are received.
 * @author lipei
 * @since 0.32.5
 */
public class InHeader <: RPCStats {

    //If the InHeader is from the client, the Client is true.
    public var client: Bool = false

    // WireLength is the wire length of header.
    public var wireLength: Int64 = 0

    //Is a compression algorithm for RPC.
    public var compression: String = ""

    //Contains sent header metadata.
    public var header: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    /*
     * The following fields are valid only when the client is true.
     * FullMethod is the complete RPC method string, that is,/package.service/method.
     */
    public var fullMethod: String = ""

    public var remoteAddr: SocketAddress = EMPTY_ADDR

    public var localAddr: SocketAddress = EMPTY_ADDR

    /**
     * The Function is init constructor
     *
     * @param client of Bool, and the Default value is false
     * @param wireLength of Int64, and the Default value is 0
     * @param compression of String, and the Default value is ""
     * @param header of HashMap<String,Array<String>>, and the Default value is HashMap<String,Array<String>>()
     * @param fullMethod of String, and the Default value is ""
     * @param remoteAddr of SocketAddress, and the Default value is EMPTY_ADDR
     * @param localAddr of SocketAddress, and the Default value is EMPTY_ADDR
     * @since 0.32.5
     */
    public init(client!: Bool = false, wireLength!: Int64 = 0, compression!: String = "",
            header!: HashMap<String, Array<String>> = HashMap<String, Array<String>>(),
            fullMethod!: String = "", remoteAddr!: SocketAddress = EMPTY_ADDR,
            localAddr!: SocketAddress = EMPTY_ADDR) {
        this.client = client
        this.wireLength = wireLength
        this.compression = compression
        this.header = header
        this.fullMethod = fullMethod
        this.remoteAddr = remoteAddr
        this.localAddr = localAddr
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isRPCStats():Unit {}
}

/**
 * Contains stats when a trailer is received.
 * @author lipei
 * @since 0.32.5
 */
public class InTrailer <: RPCStats {
    public var client: Bool
    public var wireLength: Int64
    public var trailer: HashMap<String, Array<String>>

    /**
     * The Function is init constructor
     *
     * @param client of Bool, and the Default value is false
     * @param wireLength of Int64, and the Default value is 0
     * @param trailer of HashMap<String,Array<String>>, and the Default value is HashMap<String,Array<String>>()
     * @since 0.32.5
     */
    public init(client!: Bool = false, wireLength!: Int64 = 0,
            trailer!: HashMap<String, Array<String>> = HashMap<String, Array<String>>()) {
        this.client = client
        this.wireLength = wireLength
        this.trailer = trailer
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isRPCStats():Unit {}
}

/**
 * Contains information about outgoing payloads.
 * @author lipei
 * @since 0.32.5
 */
public class OutPayload <: RPCStats {

    public var client: Bool

    //The payload is the original type of payload.
    public var payload: Any

    //The data is a serialized message payload.
    public var data: Array<UInt8>
    public var length: Int64 = 0
    public var wireLength: Int64 = 0
    public var sentTime: DateTime = DateTime.now()

    public init(client!: Bool = false,
                payload!: Any,
                data!: Array<UInt8> = EMPTY_ARRAY_UINT8,
                length!: Int64 = 0,
                wireLength!: Int64 = 0,
                sentTime!: DateTime = DateTime.now()
    ) {
        this.client = client
        this.payload = payload
        this.data = data
        this.length = length
        this.wireLength = wireLength
        this.sentTime = sentTime
    }

    /**
     * The Function is getOutPayload
     *
     * @param client of Bool
     * @param msg of Any
     * @param data of Array<UInt8>
     * @param payload of Array<UInt8>
     * @param t of Time
     *
     * @return Type of OutPayload
     * @since 0.32.5
     */
    public static func getOutPayload(client: Bool, msg: Any, data: Array<UInt8>, payload: Array<UInt8>, t: DateTime): OutPayload {
        return OutPayload(
            client:     client,
            payload:    msg,
            data:       data,
            length:     data.size,
            wireLength: payload.size + Int64(HEADER_LEN),
            sentTime:   t
        )
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isRPCStats():Unit {}
}

/**
 * Contains statistics when headers are received.
 * @author lipei
 * @since 0.32.5
 */
public class OutHeader <: RPCStats {

    public var client: Bool = false
    public var compression: String = ""
    public var header: HashMap<String, Array<String>> = HashMap<String, Array<String>>()
    public var fullMethod: String = ""
    public var remoteAddr: SocketAddress = EMPTY_ADDR
    public var localAddr: SocketAddress = EMPTY_ADDR

    /**
     * The Function is init constructor
     *
     * @param client of Bool, and the Default value is false
     * @param compression of String, and the Default value is ""
     * @param header of HashMap<String,Array<String>>, and the Default value is HashMap<String,Array<String>>()
     * @param fullMethod of String, and the Default value is ""
     * @param remoteAddr of SocketAddress, and the Default value is EMPTY_ADDR
     * @param localAddr of SocketAddress, and the Default value is EMPTY_ADDR
     * @since 0.32.5
     */
    public init(client!: Bool = false, compression!: String = "",
            header!: HashMap<String, Array<String>> = HashMap<String, Array<String>>(),
            fullMethod!: String = "", remoteAddr!: SocketAddress = EMPTY_ADDR,
            localAddr!: SocketAddress = EMPTY_ADDR) {
        this.client = client
        this.compression = compression
        this.header = header
        this.fullMethod = fullMethod
        this.remoteAddr = remoteAddr
        this.localAddr = localAddr
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isRPCStats():Unit {}
}

/**
 * Contains statistics when sending trailers.
 * @author lipei
 * @since 0.32.5
 */
public class OutTrailer <: RPCStats {
    public var client: Bool
    public var wireLength: Int64
    public var trailer: HashMap<String, Array<String>>

    /**
     * The Function is init constructor
     *
     * @param client of Bool, and the Default value is false
     * @param wireLength of Int64, and the Default value is 0
     * @param trailer of HashMap<String,Array<String>>, and the Default value is HashMap<String,Array<String>>()
     * @since 0.32.5
     */
    public init(client!: Bool = false, wireLength!: Int64 = 0, trailer!: HashMap<String, Array<String>> = HashMap<String, Array<String>>()) {
        this.client = client
        this.wireLength = wireLength
        this.trailer = trailer
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isRPCStats():Unit {}
}

/**
 * contains statistics at the end of the RPC.
 * @author lipei
 * @since 0.32.5
 */
public class End <: RPCStats {

    public var client: Bool = false
    public var beginTime: DateTime = DateTime.now()
    public var endTime: DateTime = DateTime.now()
    public var trailer: HashMap<String, Array<String>> = HashMap<String, Array<String>>()

    public var error: GrpcError = NULL_ERR

    /**
     * The Function is init constructor
     *
     * @param client of Bool, and the Default value is false
     * @param beginTime of Time, and the Default value is Time.now()
     * @param endTime of Time, and the Default value is Time.now()
     * @param trailer of HashMap<String,Array<String>>, and the Default value is HashMap<String,Array<String>>()
     * @param error of GrpcError, and the Default value is NULL_ERR
     * @since 0.32.5
     */
    public init(client!: Bool = false,
                beginTime!: DateTime = DateTime.now(),
                endTime!: DateTime = DateTime.now(),
                trailer!: HashMap<String, Array<String>> = HashMap<String, Array<String>>(),
                error!: GrpcError = NULL_ERR){
        this.client = client
        this.beginTime = beginTime
        this.endTime = endTime
        this.trailer = trailer
        this.error = error
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isRPCStats() {}
}

/**
 * Contains statistics about connections.
 * @author lipei
 * @since 0.32.5
 */
public interface ConnStats {
    func isConnStats(): Unit
    /*
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    func isClient(): Bool
}

/**
 * Contains the status when the connection was established.
 * @author lipei
 * @since 0.32.5
 */
public class ConnBegin <: ConnStats {

    public var client: Bool = false

    /**
     * The Function is init constructor
     *
     * @param client of Bool
     * @since 0.32.5
     */
    public init(client!: Bool = false) {
        this.client = client
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isConnStats(): Unit {}
}

/**
 * Contains the state at the end of the connection.
 * @author lipei
 * @since 0.32.5
 */
public class ConnEnd <: ConnStats {
    public var client: Bool = false

    /**
     * The Function is init constructor
     *
     * @param client of Bool
     * @since 0.32.5
     */
    public init(client!: Bool = false) {
        this.client = client
    }

    /**
     * The Function is isClient
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public func isClient(): Bool {
        return this.client
    }

    public func isConnStats(): Unit {}
}
