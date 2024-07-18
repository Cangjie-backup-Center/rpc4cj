/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the Stream class.
 */
package rpc4cj.grpc

/**
 * The interface is Stream
 * @author chenshushen
 * @since 0.30.4
 */
public interface GrpcStream  {
    /*
     * The Function is sendMsg
     *
     * @param m of Any
     *
     * @return Type of ArrayList<UInt8>
     */
    func sendMsg(m: MessageLite): Array<UInt8>

    /*
     * The Function is recvMsg
     *
     * @param output of Any
     * @param data of ArrayList<UInt8>
     *
     * @return Type of Unit
     */
    func recvMsg(output: MessageLite, data: Array<UInt8>): Unit
}

/*
 * The class is StreamDesc
 * @author chenshushen
 * @since 0.30.4
 */
public class StreamDesc {
    /* var member streamName type is String */
    var streamName: String = ""

    /* var member serverStreams type is Bool */
    var serverStreams: Bool = true
    /* var member clientStreams type is Bool */
    var clientStreams: Bool = true

    //the method was called by the handler
    var handler: StreamHandler = StreamHandler(defaultAnyAndServerStreamToGrpcError)

    protected var isNone: Bool = false

    public init (streamName!: String = "", serverStreams!: Bool = true, clientStreams!: Bool = true,
            handler!: StreamHandler = StreamHandler(defaultAnyAndServerStreamToGrpcError),
            isNone!: Bool = false) {
        this.streamName = streamName
        this.serverStreams = serverStreams
        this.clientStreams = clientStreams
        this.handler = handler
        this.isNone = isNone
    }

    /*
     * The Function is init constructor
     *
     * @param serverStreams of Bool
     * @param clientStreams of Bool
     */
    init (serverStreams: Bool, clientStreams: Bool) {
        this.serverStreams = serverStreams
        this.clientStreams = clientStreams
    }

    public func isNull(): Bool {
        return this.isNone
    }
}