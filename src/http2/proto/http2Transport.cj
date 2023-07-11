/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */
/**
 * @file The file declars the xxxx class.
 */

package http2.proto

from encoding import url.*

public open class H2Transport <: H1RoundTripper {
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

    // override
    public override func roundTrip(h1req: Request): H1Response{
        let req = H2Request(h1req)
        var scheme = req.url.scheme
        try {
            h1req.header.checkHeaderNameVal()
        } catch(e: Exception) {
            return H1Response()
        }
        if (req.url.hostName.isEmpty()) {
            throw HttpException("http: no Host in request URL")
        }
        let url = authorityAddr(h1req.url.scheme, h1req.url.hostName+":"+h1req.url.port)
        //let url = authorityAddr(h1req.url.scheme, h1req.url.host)
        return match (this.connPool.get(url)) {
            case Some(v) => v.doRequest(req).resp
            case None => 
                let clientConnection = H2ClientConn.createClientConn(this, this.createClient(req))
                this.connPool.put(url, clientConnection)
                clientConnection.doRequest(req).resp
        }
    }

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
                    vv.verifyMode = VerifyNone
                    return createClientSocket(TCP, host, port, vv)
                case None =>
                    var cfg = TlsClientConfig("")
                    cfg.verifyMode = VerifyNone
                    this.tlsClientCfg = cfg
                    return createClientSocket(TCP, host, port, cfg)
            }
        } else {
            return createClientSocket(TCP, host, port)
        }
    }

    protected func createClientSocket(net: SocketNet, address: String, port: UInt16): SyncSockClient {
        let client: Socket = Socket(net, address, port)
        client.connect()
        // client.noDelay = true
        client.quickAck = true
        return SyncSockClient(client)
    }

    protected func createClientSocket(net: SocketNet, address: String, port: UInt16, cfg: TlsClientConfig): SyncSockClient {
        var h2cfg = cfg
        h2cfg.alpnList = ["h2"]
        let client = TlsSocket(net, address, port, h2cfg)
        client.connect()
        return SyncSockClient(client)
    }
}

class ConnectionPool {
    let connPool = HashMap<String, LinkedList<H2ClientConn>>()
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
                let list = LinkedList<H2ClientConn>()
                list.append(conn)
                this.connPool[url] = list
            case Some(list) => list.prepend(conn)
        }
    }
}

