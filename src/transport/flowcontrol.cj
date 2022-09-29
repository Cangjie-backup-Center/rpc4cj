package transport


let NULL_WRITEQUOTA: WriteQuota = WriteQuota()
let NULL_INFLOW: InFlow = InFlow()

/*
 * It is a soft limit on the amount of data that can be scheduled before some data is written.
 * @author chenshushen
 * @since 0.30.4
 */
public class WriteQuota {
    /* var member quota type is Int32 */
    protected var quotaNum: AtomicInt32 = AtomicInt32(0)
    public prop var quota: Int32 {
        get() { return this.quotaNum.load() }
        set(value) { this.quotaNum.store(value) }
    }

    /* var member ch type is Int32 */
    var ch: Int32 = 0
    /* var member done type is Int32 */
    var done: Int32 = 0

    //Called by loopyWriter to return the quota to. It is implemented as a field so that it can be updated by testing.
    protected var replenish: (Int64) -> Unit = defaultInt64ToUnit

    protected var isNone: Bool = false

    /**
     * The Function is init constructor
     *
     * @param quota of Int32
     */
    public init(quota: Int32) {
        this.quota = quota
        this.replenish = this.realReplenish
    }

    public init() {
        this.isNone = true
    }

    public func isNull(): Bool {
        return this.isNone
    }

    public func get(sz: Int32): GrpcError {
        if (this.quota > 0) {
            this.quotaNum.fetchAdd(-sz)
        }
        return NULL_ERR
    }

    public func realReplenish(n: Int64): Unit {
        let sz: Int32 = Int32(n)
        this.quotaNum.fetchAdd(sz)
    }
}

//Inflow Processing Inbound Flow Control
public class InFlow {
    protected let mu: ReentrantMutex = ReentrantMutex()

    //Inbound flow control limit for pending data.
    protected var limit: UInt32 = 0

    //All data received but not used by the application.
    protected var pendingData: UInt32 = 0

    /*
     * The amount of data consumed by the application for which the grpc has not yet sent window updates.
     * Used to reduce the frequency of window updates.
     */
    protected var pendingUpdate: UInt32 = 0

    //Increment is an additional window update given by the receiver when the application is reading data that is greater than the inflow limit.
    protected var delta: UInt32 = 0

    public init(){}

    public init(limit: UInt32) {
        this.limit = limit
    }

    public func newLimit(n: UInt32):Unit {
        synchronized(this.mu){
            this.limit = n
        }
    }


    public func maybeAdjust(num: UInt32): UInt32 {
        var n: UInt32 = num
        if (n > UInt32(Int32.Max)) {
            n = UInt32(Int32.Max)
        }
        synchronized(this.mu) {
            let estSenderQuota: Int32 = Int32(this.limit - (this.pendingData + this.pendingUpdate))
            let estUntransmittedData: Int32 = Int32(n - this.pendingData)
            if (estUntransmittedData > estSenderQuota) {
                if ((this.limit + n) > UInt32(maxWindowSize)) {
                    this.delta = UInt32(maxWindowSize) - this.limit
                } else {
                    this.delta = n
                }
                return this.delta
            }
        }
        return 0
    }
    
    /*
     * When some data frames are received, onData will be called.
     * It updates pendingData.
     */
    public func onData(n: UInt32): GrpcError {
        synchronized(this.mu) {
            this.pendingData += n
            if ((this.pendingData + this.pendingUpdate) > (this.limit + this.delta)) {
                let rcvd: UInt32 = this.pendingData + this.pendingUpdate
                return GrpcError(GrpcUnknown, "received ${rcvd}-bytes data exceeding the limit ${this.limit} bytes")
            }
        }
        return NULL_ERR
    }
    
    /*
     * OnRead is called when the application reads data.
     * It returns the size of the window to send to the peer.
     */
    public func onRead(num: UInt32): UInt32 {
        var n: UInt32 = num
        synchronized(this.mu) {
            if (this.pendingData == 0) {
                return 0
            }
            this.pendingData -= n
            if (n > this.delta) {
                n -= this.delta
                this.delta = 0
            } else {
                this.delta -= n
                n = 0
            }
            this.pendingUpdate += n
            if (this.pendingUpdate >= (this.limit / 4)) {
                let wu: UInt32 = this.pendingUpdate
                this.pendingUpdate = 0
                return wu
            }
        }
        return 0
    }
}

class TrInFlow {
    protected var limit: UInt32 = 0
    protected var unacked: UInt32 = 0
    protected var effectiveWindowSize: AtomicUInt32 = AtomicUInt32(0)

    protected var isNone: Bool = false

    init() {
        this.isNone = true
    }

    init(n: UInt32) {
        this.limit = n
    }

    public func newLimit(n: UInt32): UInt32 {
        let d: UInt32 = n - this.limit
        this.limit = n
        this.updateEffectiveWindowSize()
        return d
    }

    /*
    public func isNull(): Bool {
        return this.isNone
    }
    */

    protected func onData(n: UInt32): UInt32 {
        this.unacked += n
        if (this.unacked >= (this.limit/4)) {
            let num: UInt32 = this.unacked
            this.unacked = 0
            this.updateEffectiveWindowSize()
            return num
        }
        this.updateEffectiveWindowSize()
        return 0
    }

    /*
    public func reset(): UInt32 {
        let num: UInt32 = this.unacked
        this.unacked = 0
        this.updateEffectiveWindowSize()
        return num
    }
    */

    public func updateEffectiveWindowSize(): Unit {
        this.effectiveWindowSize.store(this.limit - this.unacked)
    }

    /*
    public func getSize(): UInt32 {
        return this.effectiveWindowSize.load()
    }
    */
}
