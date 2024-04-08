/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights reserved.
 * Description:
 */

/**
 * @file The file declars the ConnectionState class.
 */

package http2.proto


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


