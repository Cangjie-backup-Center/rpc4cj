/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * The file declars the ClientConn class.
 */
package grpc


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
    private var target: String = ""
    /* var member socket type is Socket */
    private var socket: Socket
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
    protected var h2client: H2ClientConn

    /*
     * The Function is init constructor
     *
     * @param target of String
     * @param socket of Socket
     */
    init(target: String, socket: Socket, h2client!: H2ClientConn = H2ClientConn.createClientConn(H2Transport(), socket)) {
        this.target = target
        this.socket = socket
        this.h2client = h2client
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
    public func invoke(method: String, input: MessageLite, output: MessageLite): Any {
        if (this.csMgr.getState() == ConState.SHUTDOWN) {
            throw Exception("connect is isClosed")
        }
        if (method.isEmpty()) { 
            throw Exception("call method is method")
        }
        var cs = ClientStream(this, method, StreamDesc(false,false))
        var result: ArrayList<UInt8> = cs.sendMsg(input)
        return cs.recvMsg(output, result)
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
        if (!this.socket.isClosed()) {
            this.socket.close()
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
        let socket: Socket = Socket(TCP, ip, port)
        socket.connect()
        var addr = AddrConn(ClientConn(addr,socket))
        addr.updateConnectivityState(ConState.CONNECTING)
        this.conns.append(addr)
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
}

/**
 * The Function is dial
 *
 * @param target of String
 *
 * @return Type of ClientConn
 */
public func dial(target: String): ClientConn {
    if (target.isEmpty()) {
        throw Exception("empty address")
    }
    return dialContext(target, ArrayList<DialOption>())
}

public func dial(target: String, opts: ArrayList<DialOption>): ClientConn {
    if (target.isEmpty()) {
        throw Exception("empty address")
    }
    return dialContext(target,opts)
}

/*
 * The Function is dialContext
 *
 * @param target of String
 *
 * @return Type of ClientConn
 */
func dialContext(target: String, opts: ArrayList<DialOption>): ClientConn {
    let (ip, port) = handleTarget(target)
    let socket: Socket = Socket(TCP, ip, port)
    let h2conn: H2ClientConn
    try {
        socket.connect()
        h2conn = H2ClientConn.createClientConn(H2Transport(), socket)
        
    } catch(e: Exception) {
        throw Exception("connect failed")
    }
    var con = ClientConn(target, socket, h2client: h2conn)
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