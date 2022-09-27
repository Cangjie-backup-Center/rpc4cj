
package grpc

/*
 * Contains various information about server-side unary RPC.
 * Interceptors can change all per rpc information.
 */
public class UnaryServerInfo {

    //The server is the service implementation provided by the user. This is read-only.
    public var server: Any

    //Is the complete RPC method string, that is,/package.service/method.
    public var fullMethod: String = ""

    public init(server!: Any, fullMethod!: String = ""){
        this.server = server
        this.fullMethod = fullMethod
    }
}

/*
 * Contains various information about server-side streaming RPC.
 * Interceptors can change all per rpc information.
 */
public class StreamServerInfo {

    public var fullMethod: String = ""
    public var isClientStream: Bool = false
    public var isServerStream: Bool = false

    init(fullMethod!: String = "",
         isClientStream!: Bool = false,
         isServerStream!: Bool = false){
        this.fullMethod = fullMethod
        this.isClientStream = isClientStream
        this.isServerStream = isServerStream
    }
}

