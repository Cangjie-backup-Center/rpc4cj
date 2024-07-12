/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2022-2024. All rights resvered.
 */

/**
 * @file
 * The file declars the ClientConn class.
 */
package grpc

from std import convert.*
import net.url.*
import resolver.passthrough.*



let DEFAULT_CLIENT_MAX_RECEIVE_MESSAGE_SIZE = 1024 * 1024 * 4
let DEFAULT_CLIENT_MAX_SEND_MESSAGE_SIZE   = Int32.Max
let DEFAULT_WRITE_BUF_SIZE = 32 * 1024
let DEFAULT_READ_BUF_SIZE  = 32 * 1024

/**
 * The class is ClientConn
 * @author chenshushen
 * @since 0.30.4
 */
public class ClientConn {
    /* var member target type is String */
    protected var target: String = ""
    /* var member socket type is Socket */
    protected var socket: Option<StreamingSocket> = Option<StreamingSocket>.None
    /* var member socket type is Socket */
    protected var tlsSocket: Option<TlsSocket> = Option<TlsSocket>.None
    /* var member csMgr type is connectivityStateManager */
    private var csMgr: connectivityStateManager
    /* var member conns type is ArrayList<AddrConn> */
    private var conns: ArrayList<AddrConn> = ArrayList<AddrConn>()
    /* var member sc type is ServiceConfig */
    private var sc: ServiceConfig = ServiceConfig()
    /* var member mu type is ReentrantMutex */
    protected var mu: ReentrantMutex = ReentrantMutex()
    /* var member mkp type is ClientParameters */
    var mkp: ClientParameters = ClientParameters()
    var dopts=             defaultDialOptions()
    var parsedTarget: resolver.Target = resolver.Target()
    protected var h2conn: Option<H2ClientConn> = Option<H2ClientConn>.None
    protected var unary: Option<UnaryInvoker> = Option<UnaryInvoker>.None
    protected var Streamunary: Option<StreamClientInterceptor> = Option<StreamClientInterceptor>.None
    protected var compressor: String = ""
    protected var md: MetaData = MetaData()
    protected var header: MetaData = MetaData()


    init() {
        this.csMgr = connectivityStateManager()
    }
    /*
     * The Function is init constructor
     *
     * @param target of String
     * @param socket of Socket
     */
    init(target: String, socket: StreamingSocket) {
        this.target = target
        this.socket = socket
        this.csMgr = connectivityStateManager()
    }

    /**
     * The Function is invoke
     *
     * @param method of String
     * @param input of Any
     * @param output of Any
     *
     * @return Type of Any
     */
    public func invoke(method: String, input: MessageLite, output: MessageLite, md!: MetaData = MetaData(), header!: MetaData =  MetaData()): Any {
        this.header = header
        this.md = md
        if (this.csMgr.getState() == ConState.SHUTDOWN) {
            throw Exception("connect is isClosed")
        }
        if (method.isEmpty()) { 
            throw Exception("call method is method")
        }
        var cs = ClientStream(this, method)
        let result: Array<UInt8> = cs.sendMsg(input)
        cs.recvMsg(output, result)
        match (dopts.unaryInt) {
            case Some(v) => v.orderUnaryClientInterceptor(method, input, output)
            case None => ()
        }
        return output
    }

    /**
     * The Function is getTarget
     *
     * @return Type of String
     */
    public func getTarget(): String {
        return this.target
    }

    /**
     * The Function is close
     *
     */
    public func close() {
        if (!this.socket.getOrThrow().isClosed()) {
            this.socket.getOrThrow().close()
            this.csMgr.updateState(ConState.SHUTDOWN)
        }
    }

    /**
     * The Function is getState
     *
     * @return Type of ConState
     */
    public func getState(): ConState {
        return this.csMgr.getState()
    }

    /**
     * The Function is newAddrConn
     *
     * @param addr of String
     *
     * @return Type of Unit
     */
    public func newAddrConn(addr: String): Unit {
        let (ip, port) = handleTarget(addr)
        let socket: TcpSocket = TcpSocket(ip, portTrans(port))
        socket.connect()
        var newaddr = AddrConn(ClientConn(addr,socket))
        newaddr.updateConnectivityState(ConState.CONNECTING)
        this.conns.append(newaddr)
    }

    /**
     * The Function is WaitForStateChange
     *
     * @param sourceState of ConState
     *
     * @return Type of Bool
     */
    public func WaitForStateChange(sourceState: ConState): Bool {
        while(true) {
            if (this.csMgr.getState() == sourceState) {
                return true
            }
            if (this.csMgr.getState() == INVALID_STATE) {
                break
            }
            return false
        }
        return false
    }

    /*
     * The Function is GetServiceConfig
     *
     * @return Type of ServiceConfig
     */
    private func GetServiceConfig(): ServiceConfig {
        return this.sc
    }

    /**
     * The Function is GetMethodConfig
     *
     * @param method of String
     *
     * @return Type of MethodConfig
     */
    public func GetMethodConfig(method: String): MethodConfig {
        var sc = GetServiceConfig()
        if(getTarget().isEmpty()){
            return MethodConfig()
        }
        if (sc.Methods.contains(method)) {
            return sc.Methods.get(method).getOrThrow()
        }
        throw Exception("method: ${method} not found")
    }

    func parseTargetAndFindResolver(): (resolver.Builder) {
        var rb: resolver.Builder
        if(!this.target.contains("/")) {
            this.parsedTarget.endpoint = this.target
            return get(getDefaultScheme())
        }
        var (parsedTarget, err) = parseTarget(this.target)
        if (!err.isNull()) {
            throw Exception("dial target ${this.target} parse failed: %v")
        } else {
            rb = this.getResolver(parsedTarget.scheme)
            this.parsedTarget = parsedTarget
            return rb
        }
    }

    func getResolver(scheme: String): resolver.Builder {
        for (rb in this.dopts.resolvers) {
            if (scheme == rb.scheme()) {
                return rb
            }
        }
        return resolver.get(scheme)
    }

    /**
     * The Function is newStreamClient
     *
     * @return Type of ClientStream
     */
    public func newStreamClient(): ClientStream {
        match (this.socket) {
            case None => 
                match (this.tlsSocket) {
                    case None => throw Exception("socket is not connected")
                    case Some(_) => ()
                }
            case Some(_) => ()
        }
        if (this.csMgr.getState() == ConState.SHUTDOWN) {
            throw Exception("connect is isClosed")
        }
        return ClientStream(this, "")
    }

    /**
     * The Function is useCompressor
     * enable gzip Compressor
     */
    public func useCompressor(): Unit {
        this.compressor = "zlib"
    }
}

/**
 * The Function is dial
 *
 * @param target of String
 *
 * @return Type of ClientConn
 */
public func dial(target: String, cfg!: TlsClientConfig = TlsClientConfig()): ClientConn {
    if (target.isEmpty()) {
        throw Exception("empty address")
    }
    return dialContext(target, ArrayList<DialOption>(), cfg)
}

public func dial(target: String, opts: ArrayList<DialOption>, cfg!: TlsClientConfig = TlsClientConfig()): ClientConn {
    if (target.isEmpty()) {
        throw Exception("empty address")
    }
    return dialContext(target,opts, cfg)
}

/*
 * The Function is dialContext
 *
 * @param target of String
 *
 * @return Type of ClientConn
 */
func dialContext(target: String, opts: ArrayList<DialOption>, cfg: TlsClientConfig): ClientConn {
    initPassThrough()
    var con = ClientConn()
    con.target = target
    for (opt in opts) {
        //apply DialOption seetings
        opt.apply(con.dopts)
    }
    // Determine the resolver to use.
    var resolverBuilder = con.parseTargetAndFindResolver()
    var (res,_) = resolverBuilder.build(con.parsedTarget)
    res.resolveNow(resolver.ResolveNowOptions())
    var resolved = res.getTarget()
    res.close()
    let (ip, port) = handleTarget(resolved)

    let noneTls: Bool = match (cfg.verifyMode) {
        case Default => true
        case TrustAll => true
        case _ => false
    }
    let socket: TcpSocket = TcpSocket(ip, portTrans(port))
    let tlsSocket = TlsSocket.client(socket,clientConfig: cfg)
    socket.keepAlive = SocketKeepAliveConfig(
        interval: Duration.hour * 24,
        count: 15
    )

    try {
        if (noneTls) {
            socket.connect()
            socket.noDelay = true
            socket.quickAcknowledge = true
        } else {
            socket.connect()
            tlsSocket.handshake()
        }
    } catch(e: Exception) {
        throw Exception("connect failed: ${e.message}")
    }
    con.target = resolved
    if (noneTls) {
        con.socket = socket
        con.h2conn = H2ClientConn.createClientConn(H2Transport(), SyncSockClient.build(socket))
    } else {
        con.tlsSocket = tlsSocket
        con.h2conn = H2ClientConn.createClientConn(H2Transport(), SyncSockClient.build(tlsSocket))
    }

    for (opt in opts) {
        opt.apply(con.dopts)
    }
    return con
}

/*
 * The class is connectivityStateManager
 * @author chenshushen
 * @since 0.30.4
 */
class connectivityStateManager {
    /* let member lock */
    private let lock = ReentrantMutex()
    /* var member state type is ConState */
    private var state: ConState

    /*
     * The Function is init constructor
     *
     */
    init(){
        state = ConState.IDLE
    }

    /*
     * The Function is updateState
     *
     * @param state of ConState
     */
    func updateState(state: ConState) {
        lock.lock()
        if (this.state == ConState.SHUTDOWN) {
            lock.unlock()
            return
        }
        if (this.state == state) {
            lock.unlock()
            return
        }
        this.state = state
        lock.unlock()
    }

    /*
     * The Function is getState
     *
     * @return Type of ConState
     */
    func getState(): ConState {
        lock.lock()
        var state = this.state
        lock.unlock()
        return state
    }
}

/*
 * The class is AddrConn
 * @author chenshushen
 * @since 0.30.4
 */
class AddrConn {
    /* var member cc type is ClientConn */
    private var cc: ClientConn
    /* var member state type is ConState */
    private var state: ConState = ConState.IDLE
    /* var member ClientParameters type is ClientParameters */
    private var ClientParameters: ClientParameters = ClientParameters()

    /*
     * The Function is init constructor
     *
     * @param cc of ClientConn
     */
    init(cc: ClientConn) {
        this.cc = cc
    }

    /*
     * The Function is updateConnectivityState
     *
     * @param s of ConState
     */
    func updateConnectivityState(s: ConState) {
        if (this.state == s) {
            return
        }
        this.state = s
    }
}

func parseTarget(target: String): (resolver.Target, GrpcError) {
    var u = Parse(target)
    // For targets of the form "[scheme]://[authority]/endpoint, the endpoint
    // value returned from url.Parse() contains a leading "/". Although this is
    // in accordance with RFC 3986, we do not want to break existing resolver
    // implementations which expect the endpoint without the leading "/". So, we
    // end up stripping the leading "/" here. But this will result in an
    // incorrect parsing for something like "unix:///path/to/socket". Since we
    // own the "unix" resolver, we can workaround in the unix resolver by using
    // the `URL` field instead of the `Endpoint` field.
    var endpoint = u.Path
    if (endpoint == "") {
        endpoint = u.Opaque
    }
    endpoint = trimPrefix(endpoint, "/")
    var newtarget = resolver.Target()
    newtarget.scheme = u.Scheme
    newtarget.authority = u.Host
    newtarget.endpoint = endpoint
    newtarget.url = u
    return (newtarget, NULL_ERR)
}

/**
 * TrimPrefix returns s without the provided leading prefix string.
 * If s doesn't start with prefix, s is returned unchanged.
 */
func trimPrefix(s: String, prefix: String): String {
    if (hasPrefix(s, prefix)) {
        return s[prefix.size..]
    }
    return s
}

/**
 * HasPrefix tests whether the string s begins with prefix.
 */
func hasPrefix(s: String, prefix: String): Bool {
    return s.size >= prefix.size && s[0..prefix.size] == prefix
}

/*
 * The Function is handleTarget
 *
 * @param target of String
 *
 * @return Type of (String, UInt16)
 */
func handleTarget(target: String): (String, UInt16) {
    var ipaddress = target.split("/")[0]
    var address = ipaddress.split(":")
    return (address[0].toString(), UInt16.parse(address[1].toString()))
}