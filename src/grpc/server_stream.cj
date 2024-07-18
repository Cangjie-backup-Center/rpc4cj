/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the ServerStream class.
 */
package rpc4cj.grpc


/**
 * The class is ServerStream inherited from Stream. Implement server-side flow.
 * @author lipei
 * @since 0.32.5
 */
public class ServerStream <: Stream {

    protected var stss: ServerTransport
    protected var stream: Stream = Stream(isNone: true)//transport.cj中
    protected var parser: Parser = Parser()

    protected var codec: BaseCodec = BaseCodec()

    protected var maxReceiveMessageSize: Int64 = 0
    protected var maxSendMessageSize: Int64 = 0

    protected var statsHandler: Array<GrpcHandler> = Array<GrpcHandler>()

    protected let muLock: ReentrantMutex = ReentrantMutex()

    /**
     * The Function is init constructor
     *
     * @param stss of ServerTransport
     * @param stream of Stream, and the Default value is Stream(isNone
     * @param Stream=Stream(isNone of true)
     * @param parser of Parser, and the Default value is Parser()
     * @param codec of BaseCodec, and the Default value is BaseCodec()
     * @param maxReceiveMessageSize of Int64, and the Default value is 0
     * @param maxSendMessageSize of Int64, and the Default value is 0
     * @param statsHandler of Array<GrpcHandler>, and the Default value is Array<GrpcHandler>()
     * @since 0.32.5
     */
    public init(stss!: ServerTransport,
            stream!: Stream = Stream(isNone: true),
            parser!: Parser = Parser(),
            codec!: BaseCodec = BaseCodec(),
            maxReceiveMessageSize!: Int64 = 0,
            maxSendMessageSize!: Int64 = 0,
            statsHandler!: Array<GrpcHandler> = Array<GrpcHandler>()
            ) {
        super()
        this.stss = stss
        this.stream = stream
        this.parser = parser
        this.codec = codec
        this.maxReceiveMessageSize = maxReceiveMessageSize
        this.maxSendMessageSize = maxSendMessageSize
        this.statsHandler = statsHandler
    }

    /**
     * Set header metadata. It can be called multiple times.
     * When called multiple times, all provided metadata will be merged.
     *
     *  All the metadata will be sent out when one of the following happens:
     *   - ServerStream.SendHeader() is called;
     *   - The first response is sent out;
     *   - An RPC status is sent out (error or success).
     *
     * @param md of HashMap<String,Array<String>>
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public override func setHeader(md: HashMap<String, Array<String>>): GrpcError {
        if (md.size == 0) {
            return NULL_ERR
        }
        let err: String = validate(md)
        if (!err.isEmpty()) {
            return GrpcError(insideInternal, err)
        }
        return this.stream.setHeader(md)
    }

    /**
     * Send header metadata.
     * The supplied md and headers set by SetHeader() will be sent.
     * If called multiple times, it will fail.
     *
     * @param md of HashMap<String,Array<String>>
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public override func sendHeader(md: HashMap<String, Array<String>>): GrpcError {
        var str: String = validate(md)
        if (!str.isEmpty()) {
            return GrpcError(insideInternal, str)
        }
        return this.stss.writeHeader(this.stream, md)
    }

    /**
     * Sets the tail metadata that will be sent with RPC status.
     * When called multiple times, all provided metadata will be merged.
     *
     * @param md of HashMap<String,Array<String>>
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public override func setTrailer(md: HashMap<String, Array<String>>): GrpcError {
        if (md.size == 0) {
            return NULL_ERR
        }
        this.stream.setTrailer(md)
        return NULL_ERR
    }

    /**
     * Send a message. When an error occurs, SendMsg aborts the flow and returns an error directly.
     *  SendMsg blocks until:
     *    - There is sufficient flow control to schedule m with the transport, or
     *    - The stream is done, or
     *    - The stream breaks.
     * SendMsg will not wait until the client receives the message.
     * Closing the flow prematurely can result in message loss.
     *
     * It is safe for a goroutine to call SendMsg and another goroutine to call RecVMS on the same stream at the same time,
     * However, it is not safe to call SendMsg on the same class in different goroutines.
     *
     * @param m of Any
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public func sendMsg(m: MessageLite): GrpcError {
        var err: GrpcError = NULL_ERR
        func sendMsgInside() {
            if (!err.isNull() && !(err is EOFError)) {
                this.stss.writeStatus(this.stream, err)
            }
            if (isOn() && err.isNull()) {
                this.stss.incrMsgSent()
            }
        }

        let compress: String = stream.getRecvCompress()
        var flagCompress: Bool = false
        if (compress == "gzip") {
            flagCompress = true
        }

        //We only have one compression of zlib library, which is not applicable to cp/dc or comp/dcomp
        let (hdr, payload, data, errPM): (Array<Byte>, Array<Byte>, Array<Byte>, GrpcError)= prepareMsg(m, this.codec, flagCompress)
        if (!errPM.isNull()) {
            sendMsgInside()
            return errPM
        }

        if (payload.size > this.maxSendMessageSize) {
            sendMsgInside()
            return GrpcError(ResourceExhausted, "trying to send message larger than max (${payload.size} vs. ${this.maxSendMessageSize})")
        }
        err = this.stss.write(this.stream, hdr, payload)
        if (!err.isNull()) {
            sendMsgInside()
            return toRPCErr(err)
        }
        if (this.statsHandler.size != 0) {
            let nowTime: DateTime = DateTime.now()
            let num: Int64 = this.statsHandler.size
            for (i in 0..num) {
                let sh: GrpcHandler = this.statsHandler[i]
                sh.handleRPC(OutPayload.getOutPayload(false, m, data, payload, nowTime))
            }
        }
        sendMsgInside()
        return NULL_ERR
    }

    /**
     * Block until it receives the message in m or the flow is completed.
     * When the client executes CloseSend, it returns io EOF.
     * For any non EOF error, the stream will be aborted and the error contains RPC state.
     * It is safe for one goroutine to call SendMsg and another goroutine to call RecVMs on the same stream at the same time,
     * but it is not safe for different goroutines to call RECVMs on the same stream.
     *
     * @param m of Any
     *
     * @return Type of GrpcError
     * @since 0.32.5
     */
    public func recvMsg(m: MessageLite): GrpcError {
        var err: GrpcError = NULL_ERR
        func recvMsgInside() {
            if (!err.isNull() && !(err is EOFError)) {
                this.stss.writeStatus(this.stream, err)
                /*
                 * A non user specified status was sent. This should be an error condition (possibly cancelled on the server side).
                 * There is no specific handling right now.
                 * The user will return the final status from the service handler, and we will log the error.
                 * This behavior is similar to an interceptor.
                 */
            }
            if (isOn() && err.isNull()) {
                this.stss.incrMsgSent()
            }
        }
        var payInfo: PayloadInfo = PayloadInfo()
        if (this.statsHandler.size != 0) {
            payInfo = PayloadInfo(0)
        }

        err = recv(this.parser, this.codec, this.stream, m, this.maxReceiveMessageSize, payInfo)
        if (!err.isNull()) {
            if (err is EOFError) {
                recvMsgInside()
                return err
            }
            if (err is ErrUnexpectedEOF) {
                err = GrpcError(insideInternal, err.msg)
            }
            recvMsgInside()
            return toRPCErr(err)
        }
        if (this.statsHandler.size != 0) {
            let num: Int64 = this.statsHandler.size
            for (i in 0..num) {
                let sh: GrpcHandler = this.statsHandler[i]
                sh.handleRPC(InPayload(
                    payload:    m,
                    data:       payInfo.uncompressedBytes,
                    length:     payInfo.uncompressedBytes.size,
                    wireLength: payInfo.wireLength + headerLen,
                    recvTime:   DateTime.now()
                ))
            }
        }
        recvMsgInside()
        return NULL_ERR
    }

    public func context():Context {
        return stream.ctx
    }
}