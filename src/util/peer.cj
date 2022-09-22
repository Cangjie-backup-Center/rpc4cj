package util

//Peer contains RPC peer information, such as address and authentication information.
public class Peer {

    //Is the peer address.
    public var addr: SocketAddress

    //Is the authentication information transmitted. Zero if transport security is not used.
    public var authInfo: Option<AuthInfo> = None

    public init(addr!: SocketAddress = EMPTY_ADDR) {
        this.addr = addr
    }
}
