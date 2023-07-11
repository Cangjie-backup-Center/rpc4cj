/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the ConnectionState class.
 */

package http2.proto

let STREAM_IDLE_MACHINE: Array<Array<StreamState>> = [
    [/*0*/IS_CLOSED, /*1*/OPEN, /*2*/RESERVED_REMOTE, /*3*/ERROR, /*4*/ERROR, /*5*/IDLE, /*6*/HALF_CLOSED_REMOTE, /*7*/HALF_CLOSED_LOCAL, /*8*/ERROR, /*9*/ERROR],
    [/*0*/ERROR, /*1*/OPEN, /*2*/RESERVED_LOCAL, /*3*/ERROR, /*4*/ERROR, /*5*/ERROR, /*6*/HALF_CLOSED_REMOTE, /*7*/HALF_CLOSED_LOCAL, /*8*/ERROR, /*9*/ERROR]
]
let STREAM_OPEN_MACHINE: Array<Array<StreamState>> = [
    [/*0*/OPEN, /*1*/OPEN, /*2*/OPEN, /*3*/IS_CLOSED, /*4*/OPEN, /*5*/OPEN, /*6*/ERROR, /*7*/ERROR, /*8*/OPEN, /*9*/HALF_CLOSED_REMOTE],
    [/*0*/OPEN, /*1*/OPEN, /*2*/OPEN, /*3*/IS_CLOSED, /*4*/OPEN, /*5*/OPEN, /*6*/ERROR, /*7*/ERROR, /*8*/OPEN, /*9*/HALF_CLOSED_LOCAL]
]
let STREAM_RESERVED_LOCAL_MACHINE: Array<Array<StreamState>> = [
    [/*0*/IS_CLOSED, /*1*/ERROR, /*2*/ERROR, /*3*/IS_CLOSED, /*4*/RESERVED_LOCAL, /*5*/RESERVED_LOCAL, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR],
    [/*0*/ERROR, /*1*/HALF_CLOSED_REMOTE, /*2*/ERROR, /*3*/IS_CLOSED, /*4*/RESERVED_LOCAL, /*5*/RESERVED_LOCAL, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR]
]

let STREAM_RESERVED_REMOTE_MACHINE: Array<Array<StreamState>> = [
    [/*0*/IS_CLOSED, /*1*/HALF_CLOSED_LOCAL, /*2*/ERROR, /*3*/IS_CLOSED, /*4*/RESERVED_REMOTE, /*5*/RESERVED_REMOTE, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR],
    [/*0*/ERROR, /*1*/ERROR, /*2*/ERROR, /*3*/IS_CLOSED, /*4*/RESERVED_REMOTE, /*5*/ERROR, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR]
]
let STREAM_HALF_CLOSED_REMOTE_MACHINE: Array<Array<StreamState>> = [
    [/*0*/IS_CLOSED, /*1*/IS_CLOSED, /*2*/IS_CLOSED, /*3*/IS_CLOSED, /*4*/HALF_CLOSED_REMOTE, /*5*/HALF_CLOSED_REMOTE, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR],
    [/*0*/HALF_CLOSED_REMOTE, /*1*/HALF_CLOSED_REMOTE, /*2*/HALF_CLOSED_REMOTE, /*3*/IS_CLOSED, /*4*/HALF_CLOSED_REMOTE, /*5*/HALF_CLOSED_REMOTE, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/IS_CLOSED]
]
let STREAM_HALF_CLOSED_LOCAL_MACHINE: Array<Array<StreamState>> = [
    [/*0*/HALF_CLOSED_LOCAL, /*1*/HALF_CLOSED_LOCAL, /*2*/HALF_CLOSED_LOCAL, /*3*/IS_CLOSED, /*4*/HALF_CLOSED_LOCAL, /*5*/HALF_CLOSED_LOCAL, /*6*/ERROR, /*7*/ERROR, /*8*/HALF_CLOSED_LOCAL, /*9*/IS_CLOSED],
    [/*0*/ERROR, /*1*/ERROR, /*2*/ERROR, /*3*/IS_CLOSED, /*4*/HALF_CLOSED_LOCAL, /*5*/HALF_CLOSED_LOCAL, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR]
]
let STREAM_CLOSED_MACHINE: Array<Array<StreamState>> = [
    [/*0*/IS_CLOSED, /*1*/IS_CLOSED, /*2*/IS_CLOSED, /*3*/IS_CLOSED, /*4*/IS_CLOSED, /*5*/IS_CLOSED, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/IS_CLOSED],
    [/*0*/IS_CLOSED, /*1*/IS_CLOSED, /*2*/IS_CLOSED, /*3*/IS_CLOSED, /*4*/IS_CLOSED, /*5*/ERROR, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/IS_CLOSED]
]

let CONNECT_IDLE_MACHINE: Array<Array<ConnectionState>> = [
    [/*0*/ERROR, /*1*/SERVER_OPEN, /*2*/ERROR, /*3*/ERROR, /*4*/IDLE, /*5*/CLIENT_OPEN, /*6*/IDLE, /*7*/IDLE, /*8*/IDLE, /*9*/IDLE, /*10*/CLOSE],
    [/*0*/ERROR, /*1*/CLIENT_OPEN, /*2*/ERROR, /*3*/ERROR, /*4*/IDLE, /*5*/SERVER_OPEN, /*6*/IDLE, /*7*/IDLE, /*8*/IDLE, /*9*/IDLE, /*10*/CLOSE]
]
let CONNECT_SERVER_OPEN_MACHINE : Array<Array<ConnectionState>> = [
    [/*0*/SERVER_OPEN, /*1*/SERVER_OPEN, /*2*/ERROR, /*3*/SERVER_OPEN, /*4*/SERVER_OPEN, /*5*/SERVER_OPEN, /*6*/SERVER_OPEN, /*7*/SERVER_OPEN, /*8*/SERVER_OPEN, /*9*/SERVER_OPEN, /*10*/CLOSE],
    [/*0*/SERVER_OPEN, /*1*/SERVER_OPEN, /*2*/SERVER_OPEN, /*3*/SERVER_OPEN, /*4*/ERROR, /*5*/SERVER_OPEN, /*6*/SERVER_OPEN, /*7*/SERVER_OPEN, /*8*/SERVER_OPEN, /*9*/SERVER_OPEN, /*10*/CLOSE]
]
let CONNECT_CLIENT_OPEN_MACHINE : Array<Array<ConnectionState>> = [
    [/*0*/CLIENT_OPEN, /*1*/CLIENT_OPEN, /*2*/CLIENT_OPEN, /*3*/CLIENT_OPEN, /*4*/CLIENT_OPEN, /*5*/CLIENT_OPEN, /*6*/CLIENT_OPEN, /*7*/CLIENT_OPEN, /*8*/CLIENT_OPEN, /*9*/CLIENT_OPEN, /*10*/CLOSE],
    [/*0*/CLIENT_OPEN, /*1*/CLIENT_OPEN, /*2*/ERROR, /*3*/CLIENT_OPEN, /*4*/ERROR, /*5*/ERROR, /*6*/CLIENT_OPEN, /*7*/CLIENT_OPEN, /*8*/CLIENT_OPEN, /*9*/CLIENT_OPEN, /*10*/CLOSE]
]
let CONNECT_CLOSE_MACHINE : Array<Array<ConnectionState>> = [
    [/*1*/ERROR, /*1*/ERROR, /*2*/ERROR, /*3*/ERROR, /*4*/ERROR, /*5*/ERROR, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR, /*10*/CLOSE],
    [/*1*/ERROR, /*1*/ERROR, /*2*/ERROR, /*3*/ERROR, /*4*/ERROR, /*5*/ERROR, /*6*/ERROR, /*7*/ERROR, /*8*/ERROR, /*9*/ERROR, /*10*/CLOSE]  
]

// nextStreamState
func updateStreamState(cs: H2ServerStream, action : Int64, streamAction: Int64): Unit {
    cs.state = match (cs.state) {
        case IDLE => STREAM_IDLE_MACHINE[action][streamAction]
        case OPEN => STREAM_OPEN_MACHINE[action][streamAction]
        case RESERVED_LOCAL => STREAM_RESERVED_LOCAL_MACHINE[action][streamAction]
        case RESERVED_REMOTE => STREAM_RESERVED_REMOTE_MACHINE[action][streamAction]
        case HALF_CLOSED_REMOTE => STREAM_HALF_CLOSED_REMOTE_MACHINE[action][streamAction]
        case HALF_CLOSED_LOCAL => STREAM_HALF_CLOSED_LOCAL_MACHINE[action][streamAction]
        case IS_CLOSED => STREAM_CLOSED_MACHINE[action][streamAction]
        case ERROR => throw Http2Exception()
    }
    match (cs.state) {
        case ERROR => throw Http2Exception()
        case _ => ()
    }
}

func updateConnState(cs: H2ServerConn, action : Int64, connAction: Int64): Unit {
    cs.connState = match (cs.connState) {
        case IDLE => CONNECT_IDLE_MACHINE[action][connAction]
        case SERVER_OPEN => CONNECT_SERVER_OPEN_MACHINE[action][connAction]
        case CLIENT_OPEN => CONNECT_CLIENT_OPEN_MACHINE[action][connAction]
        case CLOSE => CONNECT_CLOSE_MACHINE[action][connAction]
        case ERROR => throw Http2Exception()
    }
    match (cs.connState) {
        case ERROR => throw Http2Exception()
        case _ => ()
    }
}

func updateStreamState(cs: H2ClientStream, action : Int64, streamAction: Int64): Unit {
    cs.state = match (cs.state) {
        case IDLE => STREAM_IDLE_MACHINE[action][streamAction]
        case OPEN => STREAM_OPEN_MACHINE[action][streamAction]
        case RESERVED_LOCAL => STREAM_RESERVED_LOCAL_MACHINE[action][streamAction]
        case RESERVED_REMOTE => STREAM_RESERVED_REMOTE_MACHINE[action][streamAction]
        case HALF_CLOSED_REMOTE => STREAM_HALF_CLOSED_REMOTE_MACHINE[action][streamAction]
        case HALF_CLOSED_LOCAL => STREAM_HALF_CLOSED_LOCAL_MACHINE[action][streamAction]
        case IS_CLOSED => STREAM_CLOSED_MACHINE[action][streamAction]
        case ERROR => throw Http2Exception()
    }
    match (cs.state) {
        case ERROR => throw Http2Exception()
        case _ => ()
    }
}

func updateConnState(cs: H2ClientConn, action : Int64, connAction: Int64): Unit {
    cs.connState = match (cs.connState) {
        case IDLE => CONNECT_IDLE_MACHINE[action][connAction]
        case SERVER_OPEN => CONNECT_SERVER_OPEN_MACHINE[action][connAction]
        case CLIENT_OPEN => CONNECT_CLIENT_OPEN_MACHINE[action][connAction]
        case CLOSE => CONNECT_CLOSE_MACHINE[action][connAction]
        case ERROR => throw Http2Exception()
    }
    match (cs.connState) {
        case ERROR => throw Http2Exception()
        case _ => ()
    }
}

enum ConnectionState {
    | IDLE
    | SERVER_OPEN
    | CLIENT_OPEN
    | CLOSE
    | ERROR
}
extend ConnectionState <: Equatable<ConnectionState> {
    public operator func == (that: ConnectionState): Bool {
        return match((this, that)) {
            case (IDLE, IDLE)                               => true
            case (SERVER_OPEN, SERVER_OPEN)           => true
            case (CLIENT_OPEN, CLIENT_OPEN)         => true
            case (CLOSE, CLOSE)   => true
            case _ => false
        }
    }
    public operator func != (that: ConnectionState): Bool {
        return !(this == that)
    }
}


enum StreamState {
    | IDLE
    | OPEN
    | RESERVED_LOCAL
    | RESERVED_REMOTE
    | HALF_CLOSED_REMOTE
    | HALF_CLOSED_LOCAL
    | IS_CLOSED
    | ERROR
}

extend StreamState <: Equatable<StreamState> {
    public operator func == (that: StreamState): Bool {
        return match((this, that)) {
            case (IDLE, IDLE)                               => true
            case (OPEN, OPEN)                               => true
            case (RESERVED_LOCAL, RESERVED_LOCAL)           => true
            case (RESERVED_REMOTE, RESERVED_REMOTE)         => true
            case (HALF_CLOSED_REMOTE, HALF_CLOSED_REMOTE)   => true
            case (HALF_CLOSED_LOCAL, HALF_CLOSED_LOCAL)     => true
            case (IS_CLOSED, IS_CLOSED)                           => true
            case _ => false
        }
    }
    public operator func != (that: StreamState): Bool {
        return !(this == that)
    }
}

class Action {
    public static let RECV = 0
    public static let SEND = 1
}

open class BaseAction {
    public static let DATA = 0
    public static let HEADERS = 1
    public static let PUSH_PROMISE = 2
    public static let RST_STREAM = 3
    public static let WINDOW_UPDATE = 4
    public static let ALTERNATIVE_SERVICE = 5
}
class ConnAction <: BaseAction {
    public static let SETTINGS = 6
    public static let PRIORITY = 7
    public static let WINDOWS_UPDATE = 8
    public static let PING = 9
    public static let GOAWAY = 10
}
class StreamAction <: BaseAction {
    public static let UPGRADE_SERVER = 6
    public static let UPGRADE_CLIENT = 7
    public static let INFORMATIONAL_HEADERS = 8
    public static let END_STREAM = 9
}


