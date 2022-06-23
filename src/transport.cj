package grpc

from std import collection.*

class TransportStream {
    init() {}
    var id: UInt32 = 0
    var wq: WriteQuota = WriteQuota(0)
}

class ClientTransport {
    init() {}
    func Write(s: TransportStream, hdr: ArrayList<Byte>, data: ArrayList<Byte>) {
        Http2Client.Write(s,hdr,data)
    }
}

class WriteQuota {
    var quota: Int32
    var ch: Int32 = 0
    var done: Int32 = 0

    public init(quota: Int32) {
        this.quota = quota
    }

    public func get(sz: Int32) {
        while(true) {
            if (quota > 0) {
                quota -sz
                break
            }
            if (quota <- ch) {
                continue
            }
            if (quota <- done) {
                throw Exception("error stream")
            }
        }
    }
}