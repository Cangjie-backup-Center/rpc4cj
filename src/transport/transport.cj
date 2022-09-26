package transport

/*
 * It is a common interface for all gRPC server side transport implementations.
 * Methods can be called concurrently from multiple goroutines,
 * but the Write method of a given stream will be called serially.
 */
public abstract class ServerTransport <: Hashable & Equatable<ServerTransport> {

    protected let hashNum: Int64 = Random().nextInt64()

    //Receives the incoming stream using the given handler.
    public func handleStreams(handle: (Stream) -> Unit, traceCtx: (String) -> Unit): Unit

    //Sends the header metadata of the given stream. WriteHeader cannot be called on all streams.
    public func writeHeader(s: Stream, md: HashMap<String, Array<String>>): GrpcError

    //Sends data for a given stream. Write cannot be called on all streams.
    public func write(s: Stream, hdr: Array<UInt8>, data: Array<UInt8>, opts: Bool): GrpcError

    /*
     * Send the status of the stream to the client.
     * WriteStatus is the last call to the stream and always occurs.
     */
    public func writeStatus(s: Stream, st: GrpcError): GrpcError

    public func close(): Unit

    public func getRemoteAddr(): SocketAddress

    //Notify the client that this ServerTransport stops accepting new RPCs.
    public func drain(): Unit

    //Increase the number of messages sent through this transport.
    public func incrMsgSent(): Unit

    //Increase the number of messages received through this transport.
    public func incrMsgRecv(): Unit

    public func hashCode(): Int64 {
        return hashNum
    }

     public operator func ==(that: ServerTransport): Bool {
         return refEq(this, that)
     }

     public operator func !=(that: ServerTransport): Bool {
         return !refEq(this, that)
     }
}




