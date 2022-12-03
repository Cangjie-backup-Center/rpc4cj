
package transport

let active: Int64 = 0
let empty: Int64 = 1
let waitingOnStreamQuota: Int64 = 2

let clientSide: Int64 = 0
let serverSide: Int64 = 1

let maxQueuedTransportResponseFrames: Int32 = 50

public class DefaultCbItem <: CbItem {
    public func isTransportResponseFrame(): Bool {
        return false
    }
}

public let default_CbItem: DefaultCbItem = DefaultCbItem()

public interface CbItem {
    func isTransportResponseFrame(): Bool
}

//Used to register the incoming stream with the loop writer.
public class RegisterStream <: CbItem {
    protected var streamID: UInt32
    protected var wq: WriteQuota = NULL_WRITEQUOTA

    public init (streamID!: UInt32 = 0, wq!: WriteQuota = NULL_WRITEQUOTA) {
        this.streamID = streamID
        this.wq = wq
    }

    public func isTransportResponseFrame(): Bool {
        return false
    }
}

//Used to register streams on the client side.
public class HeaderFrame <: CbItem {
    protected var streamID: UInt32
    protected var hf: Array<HeaderField>

    //Valid on the server side.
    protected var endStream: Bool
    //Valid on the server side.
    protected var cleanup: CleanupStream

    protected var isClient: Bool
    protected var isServer: Bool

    //Used only on the client side.
    protected var initStream: (UInt32) -> GrpcError
    //Valid on client
    protected var onOrphaned: (GrpcError) -> Unit

    protected var onWrite: () -> Unit

    //Write quotas for created streams.
    protected var wq: WriteQuota

    public init (streamID!: UInt32 = 0, hf!: Array<HeaderField> = Array<HeaderField>(),
            endStream!: Bool = false, cleanup!: CleanupStream = CleanupStream(),
            isClient!: Bool = false, isServer!: Bool = false,
            initStream!: (UInt32) -> GrpcError = defaultUInt32ToGrpcError,
            onOrphaned!: (GrpcError) -> Unit = defaultErrorToUnit,
            onWrite!: () -> Unit = defaultUnitToUnit, wq!: WriteQuota = WriteQuota (0)) {
        this.streamID = streamID
        this.hf = hf
        this.endStream = endStream
        this.cleanup = cleanup
        this.isClient = isClient
        this.isServer = isServer
        this.initStream = initStream
        this.onOrphaned = onOrphaned
        this.onWrite = onWrite
        this.wq = wq
    }

    public func isTransportResponseFrame(): Bool {
        return !this.cleanup.isNull() && this.cleanup.rst
    }
}

public class DataFrameCbItem <: CbItem {
    protected var streamID: UInt32
    protected var endStream: Bool
    protected var h: Array<UInt8>
    protected var d: Array<UInt8>
    //Whenever part of d is written out, onEachWrite is called.
    protected var onEachWrite: () -> Unit

    public init (streamID!: UInt32 = 0,
            endStream!: Bool = false,
            h!: Array<UInt8> = EMPTY_ARRAY_UINT8,
            d!: Array<UInt8> = EMPTY_ARRAY_UINT8,
            onEachWrite!: () -> Unit = defaultUnitToUnit) {
        this.streamID = streamID
        this.endStream = endStream
        this.h = h
        this.d = d
        this.onEachWrite = onEachWrite
    }

    public func isTransportResponseFrame(): Bool {
        return false
    }
}

public class IncomingWindowUpdate <: CbItem {
    protected var streamID: UInt32
    protected var increment: UInt32

    public init (streamID!: UInt32 = 0, increment!: UInt32 = 0) {
        this.streamID = streamID
        this.increment = increment
    }

    public func isTransportResponseFrame(): Bool {
        return false
    }
}

public class OutgoingWindowUpdate <: CbItem {
    protected var streamID: UInt32
    protected var increment: UInt32

    public init (streamID!: UInt32 = 0, increment!: UInt32 = 0) {
        this.streamID = streamID
        this.increment = increment
    }

    public func isTransportResponseFrame(): Bool {
        return false
    }
}

public class IncomingSettings <: CbItem {
    protected var ss: HashMap<Int64, UInt32>

    public init(ss!: HashMap<Int64, UInt32> = HashMap<Int64, UInt32>()) {
        this.ss = ss
    }

    public func isTransportResponseFrame(): Bool {
        return true
    }
}

public class OutgoingSettings <: CbItem {
    protected var ss: HashMap<UInt16, UInt32>

    public init(ss!: HashMap<UInt16, UInt32> = HashMap<UInt16, UInt32>()) {
        this.ss = ss
    }

    public func isTransportResponseFrame(): Bool {
        return false
    }
}

public class IncomingGoAway <: CbItem {
    public func isTransportResponseFrame(): Bool {
        return false
    }
}

public class GoAway <: CbItem {
    protected var code: UInt32
    protected var debugData: Array<UInt8>
    protected var headsUp: Bool
    protected var closeConn: Bool

    public init(code!: UInt32 = 0, debugData!: Array<UInt8> = EMPTY_ARRAY_UINT8, headsUp!: Bool = false, closeConn!: Bool = false) {
        this.code = code
        this.debugData = debugData
        this.headsUp = headsUp
        this.closeConn = closeConn
    }

    public func isTransportResponseFrame(): Bool {
        return false
    }
}

public class Ping <: CbItem {
    protected var ack: Bool
    protected var data: Array<UInt8>

    public init(ack!: Bool = false, data!: Array<UInt8> = Array<UInt8>(8, item: 0)) {
        this.ack = ack
        this.data = data
    }

    public func isTransportResponseFrame(): Bool {
        return true
    }
}

public class CleanupStream <: CbItem {
    protected var streamID: UInt32
    protected var rst: Bool
    protected var rstCode: UInt32
    protected var onWrite: () -> Unit

    public init (streamID!: UInt32 = 0, rst!: Bool = false, rstCode!: UInt32 = 0, onWrite!: () -> Unit = defaultUnitToUnit) {
        this.streamID = streamID
        this.rst = rst
        this.rstCode = rstCode
        this.onWrite = onWrite
    }

    public func isTransportResponseFrame(): Bool {
        return this.rst
    }

    public func isNull(): Bool {
        return this.streamID == 0 && this.rst == false && this.rstCode == 0
    }
}


public class EarlyAbortStream <: CbItem {
    protected var httpStatus: UInt32
    protected var streamID: UInt32
    protected var contentSubtype: String
    protected var status: GrpcError
    protected var rst: Bool

    public init (httpStatus!: UInt32 = 0,
            streamID!: UInt32 = 0,
            contentSubtype!: String = "",
            status!: GrpcError = NULL_ERR,
            rst!: Bool = false) {
        this.httpStatus = httpStatus
        this.streamID = streamID
        this.contentSubtype = contentSubtype
        this.status = status
        this.rst = rst
    }

    public func isTransportResponseFrame(): Bool {
        return false
    }
}


/*
 * It is a method to transfer information to the loop.
 * Information is transmitted as a specific type of structure called a control frame.
 * The control frame not only represents the data, message or title to be sent, but also can be used to instruct the loop to update its internal state.
 * It should not be confused with HTTP2 frames, although some control frames (such as dataFrame and headerFrame) are indeed published online as HTTP2 frames.
 */
public class ControlBuffer {
    protected let mu: ReentrantMutex = ReentrantMutex()

    protected var consumerWaiting: Bool = false
    protected var list: ItemList<CbItem> = ItemList<CbItem>()

    protected var err: GrpcError = NULL_ERR

    //Counts the number of queued items that represent responses to peer initiated operations.
    protected var transportResponseFrames: Int32 = 0

    public var isClosed: Bool = false

    private var notFull: ConditionID
    private var notEmpty: ConditionID
    private let m: MultiConditionMonitor = MultiConditionMonitor()


    public init(consumerWaiting!: Bool = false,
            list!: ItemList<CbItem> = ItemList<CbItem>(),
            err!: GrpcError = NULL_ERR,
            transportResponseFrames!: Int32 = 0){
        this.consumerWaiting = consumerWaiting
        this.list = list
        this.err = err
        this.transportResponseFrames = transportResponseFrames
        synchronized(this.m) {
            this.notFull = this.m.newCondition()
            this.notEmpty = this.m.newCondition()
        }
    }

    protected func put(it: CbItem): GrpcError {
        let (flag, errCB): (Bool, GrpcError) = this.executeAndPut(defaultAnyToBool, it, fIsNull: true)
        return errCB
    }

    protected func executeAndPut(f: (Any) -> Bool, it: CbItem, fIsNull!: Bool = false): (Bool, GrpcError) {
        var wakeUp: Bool = false
        synchronized(this.mu) {
            if (!this.err.isNull()) {
                return (false, this.err)
            }
            if (!fIsNull) {
                if (!f(it)) {
                    return (false, NULL_ERR)
                }
            }

            if (this.consumerWaiting) {
                wakeUp = true
                this.consumerWaiting = false
            }
            synchronized(m) {
                this.list.enqueue(it)
                m.notify(notEmpty)
            }
            if (it.isTransportResponseFrame()) {
                this.transportResponseFrames++
            }
        }
        return (true, NULL_ERR)
    }

    protected func execute(f: (Any) -> Bool, it: Any): (Bool, GrpcError) {
        synchronized(this.mu) {
            if (!this.err.isNull()) {
                return (false, this.err)
            }
            if (!f(it)) {
                return (false, NULL_ERR)
            }
        }
        return (true, NULL_ERR)
    }

    protected func get(block: Bool): (CbItem, GrpcError) {
        while(true) {
            synchronized(this.mu) {
                if (!this.err.isNull()) {
                    return (default_CbItem, this.err)
                }
                if (!this.list.isEmpty()) {
                    let h: CbItem = this.list.dequeue()
                    if (h.isTransportResponseFrame()) {
                        this.transportResponseFrames--
                    }
                    return (h, NULL_ERR)
                }
                if (!block) {
                    return (default_CbItem, NULL_ERR)
                }
                this.consumerWaiting = true
            }
            if(block) {
                synchronized(m) {
                    while(this.list.isEmpty()){
                        m.wait(notEmpty)
                    }
                    m.notify(notFull)
                }
            }
        }
        return (default_CbItem, ErrConnClosing)
    }

    public func finish(): Unit {
        synchronized(this.mu) {
            if (!this.err.isNull()) {
                return
            }
            this.err = ErrConnClosing
            var head: Option<ItemNode<CbItem>> = this.list.dequeueAll()
            while (!isNullOptionIN(head)) {

                let headParam: ItemNode<CbItem> = head.getOrThrow()
                head = head.getOrThrow().next

                let isHeaderFrame: Bool = headParam.value is HeaderFrame
                if (!isHeaderFrame) {
                    continue
                }
                let hdr: HeaderFrame = (headParam.value as HeaderFrame).getOrThrow()
                if (!hdr.isServer && hdr.isClient) {
                    hdr.onOrphaned(ErrConnClosing)
                }
            }
        }
    }

    private func isNullOptionIN(head: Option<ItemNode<CbItem>>): Bool {
        match (head) {
            case Some(v) => return false
            case _ => return true
        }
    }
}
