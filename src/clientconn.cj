/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 *
 */
package grpc

from std import sync.*
from std import collection.*

/**
 * The class is ClientConn
 * @author chenshushen
 * @since 0.29.3
 */
public class ClientConn {
    private var target: String = ""
    private var socket: Socket
    private var csMgr: connectivityStateManager
    private var conns: ArrayList<AddrConn> = ArrayList<AddrConn>()
    private var sc: ServiceConfig = ServiceConfig()
    protected var mu: ReentrantMutex = ReentrantMutex()
    var mkp: ClientParameters = ClientParameters()

    init(target: String, socket: Socket) {
        this.target = target
        this.socket = socket
        this.csMgr = connectivityStateManager()
    }

    /**
     * The Function is invoke
     *
     * @param method of String
     * @param input of Any
     *
     * @return Type of Any
     * @since 0.29.3
     */
    public func invoke(method: String, input: Any, output: Any): Any {
        if (method.isEmpty()) { 
            throw Exception("call method is method")
        }
        var cs = ClientStream(this, method, StreamDesc(false,false))
        var result: ArrayList<UInt8> = cs.sendMsg(input)
        return cs.recvMsg(output, result)
    }

    public func getTarget(): String {
        return this.target
    }

    public func close() {
        if (!this.socket.isClosed()) {
            this.socket.close()
            this.csMgr.updateState(ConState.SHUTDOWN)
        }
    }

    public func connect() {
        this.socket.connect()
    }

    public func getState(): ConState {
        return this.csMgr.getState()
    }

    public func newAddrConn(addr: String): Unit {
        let (ip, port) = handleTarget(addr)
        let socket: Socket = Socket(TCP, ip, port)
        var addr = AddrConn(ClientConn(addr,socket))
        addr.updateConnectivityState(ConState.CONNECTING)
        this.conns.append(addr)
    }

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

    private func GetServiceConfig(): ServiceConfig {
        return this.sc
    }

    public func GetMethodConfig(method: String): MethodConfig {
        var sc = GetServiceConfig()
        if(getTarget().isEmpty()){
            return MethodConfig()
        }
        if (sc.Methods.contains(method)) {
            return sc.Methods.get(method).getOrThrow()
        }
        var i = method.lastIndexOf("/").getOrThrow()
        if (sc.Methods.contains(method.substring(0, i+1))) {
            return sc.Methods.get(method).getOrThrow()
        }
        return sc.Methods[""]
    }
}

/**
 * The Function is dial
 *
 * @param target of String
 *
 * @return Type of ClientConn
 * @since 0.29.3
 */
public func dial(target: String): ClientConn {
    if (target.isEmpty()) {
        throw Exception("empty address")
    }
    return dialContext(target)
}

func dialContext(target: String): ClientConn {
    let (ip, port) = handleTarget(target)
    let socket: Socket = Socket(TCP, ip, port)
    try {
        socket.connect()
    } catch(e: Exception) {
        println("connect failed")
    }
    return ClientConn(target, socket)
}

class connectivityStateManager {
    private let lock = ReentrantMutex()
    private var state: ConState

    init(){
        state = ConState.IDLE
    }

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

    func getState(): ConState {
        lock.lock()
        var state = this.state
        lock.unlock()
        return state
    }
}

class AddrConn {
    private var cc: ClientConn
    private var state: ConState = ConState.IDLE
    private var ClientParameters: ClientParameters = ClientParameters()

    init(cc: ClientConn) {
        this.cc = cc
    }

    func updateConnectivityState(s: ConState) {
        if (this.state == s) {
            return
        }
        this.state = s
    }

    func adjustParams(r: GoAwayReason) {
        match(r) {
            case 2 => 
                var v = ClientParameters.Time
                cc.mu.lock()
                if (v > cc.mkp.Time) {
                    cc.mkp.Time = v
                }
                cc.mu.unlock()
            case _ => ()
        }
    }
}