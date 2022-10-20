
package transport

//add arbitrary data to ping so that its ack can be recognized.
var bdpPing: Ping = Ping(data: [2, 4, 16, 16, 9, 14, 7, 7])
let bdpLimit: UInt32 = (1 << 20) * 16

public class BdpEstimator {

    //Time of sending ping.
    protected var sentAt: Time = Time.now()
    protected let mu: ReentrantMutex = ReentrantMutex()
    protected var bdp: UInt32 = 0

    //The number of bytes received in a measurement cycle.
    protected var sample: UInt32 = 0

    //The maximum bandwidth recorded so far (bytes/second).
    protected var bwMax: Float64 = 0.0
    //To track the start of a new measurement cycle.
    protected var isSent: Bool = false

    //Callback to update the window size.
    protected var updateFlowControl: (UInt32) -> Unit = defaultUInt32ToUnit
    //Number of samples collected so far.
    protected var sampleCount: UInt64 = 0

    //Round trip time (seconds)
    protected var rtt: Float64 = 0.0
    protected var isNone: Bool = false

    public init() {
        this.isNone = true
    }

    public init(sentAt!: Time = Time.now(),
                bdp!: UInt32 = 0,
                sample!: UInt32 = 0,
                bwMax!: Float64 = 0.0,
                isSent!: Bool,
                updateFlowControl!: (UInt32) -> Unit = defaultUInt32ToUnit,
                sampleCount!: UInt64 = 0,
                rtt!: Float64 = 0.0) {
        this.sentAt = sentAt
        this.bdp = bdp
        this.sample = sample
        this.bwMax = bwMax
        this.isSent = isSent
        this.updateFlowControl = updateFlowControl
        this.sampleCount = sampleCount
        this.rtt = rtt
        this.isNone = false
    }

    public init(updateFlowControl: (UInt32) -> Unit) {
        this.updateFlowControl = updateFlowControl
    }

    public func isNull(): Bool {
        return this.isNone
    }

    /*
     * Register the time of sending the bdp ping, so as to calculate the network rtt when receiving its ack.
     * When BDP is written on the line, it is called (by the controller).
     */
    public func timesnap(d: Array<UInt8>): Unit {
        if (bdpPing.data != d) {
            return
        }
        this.sentAt = Time.now()
    }

    public func add(n: UInt32): Bool {
        if (this.bdp == bdpLimit) {
            return false
        }
        if (!this.isSent) {
            this.isSent = true
            this.sample = n
            this.sentAt = Time.now()
            this.sampleCount++
            return true
        }
        this.sample += n
        return false
    }
}