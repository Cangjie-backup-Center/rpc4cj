/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights reserved.
 */
/**
 * @file The file declars the xxxx class.
 */

package rpc4cj.http2.proto

internal import stdx.encoding.url.*

public open class H2Transport {
    /*
     * Specify the TLS configuration to use with TLS clients.
     * If zero, the default configuration is used.
     */
    protected var tlsClientCfg: Option<TlsClientConfig> = None

    /*
     * You can optionally specify an alternate connection pool to use.
     * If it is zero, the default value is used.
     */
    let connPool: ConnectionPool = ConnectionPool()

    /* Createsocket is in the dorequest function of the client */
    protected func createClient(request: H2Request): SyncSockClient {
        var host: String = request.url.hostName+":"+request.url.port
        var port: UInt16 = 80
        //let isTls = if (request.url.rawurl.startsWith("https")) {
        let isTls = if (request.url.toString().startsWith("https")) {
            port = 443
            true
        } else {
            false
        }
        match(UInt16.tryParse(request.url.port)){
            case Some(v) => port = v
            case None => ()
        }
        if (isTls) {
            match(this.tlsClientCfg){
                case Some(v) =>
                    var vv = v
                    vv.verifyMode = TrustAll
                    return createClientSocket(TCP, host, port, vv)
                case None =>
                    var cfg = TlsClientConfig()
                    cfg.verifyMode = TrustAll
                    this.tlsClientCfg = cfg
                    return createClientSocket(TCP, host, port, cfg)
            }
        } else {
            return createClientSocket(TCP, host, port)
        }
    }

    protected func createClientSocket(_: SocketNet, address: String, port: UInt16): SyncSockClient {
        let client: TcpSocket = TcpSocket(address, port)
        //let client: Socket = Socket(net, address, port)
        client.connect()
        // client.noDelay = true
        //client.quickAck = true
        return SyncSockClient(client)
    }

    protected func createClientSocket(_: SocketNet, address: String, port: UInt16, cfg: TlsClientConfig): SyncSockClient {
        //let client = ClientBuilder.new().tlsConfig(cfg).readTimeout(Duration.Max).build()
        let socket: TcpSocket = TcpSocket(address, port)
        socket.connect()
        //let client = TlsSocket(net, address, port, cfg)
       // let client: TcpSocket = TlsSocket(address, port,h2cfg)
        //client.handshake() // then we are negotiating TLS
        let client = TlsSocket.client(socket,clientConfig: cfg)
        client.handshake()
        return SyncSockClient(client)
    }
}

class ConnectionPool {
    let connPool = HashMap<String, LinkedListHttp2<H2ClientConn>>()
    public func get(url: String): ?H2ClientConn {
        match (this.connPool.get(url)) {
            case None => return None
            case Some(list) =>
                let first = list.getFirst()
                if (first.closed.load()) {
                    first.clear()
                    return None
                }
                return first
        }
    }

    public func put(url: String, conn: H2ClientConn) {
        match (this.connPool.get(url)) {
            case None => 
                let list = LinkedListHttp2<H2ClientConn>()
                list.append(conn)
                this.connPool[url] = list
            case Some(list) => list.prepend(conn)
        }
    }
}

