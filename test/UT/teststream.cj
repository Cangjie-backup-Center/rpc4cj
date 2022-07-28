package grpc

@Test
public class Mytest{
    @TestCase
    func mytest(): Unit {
        var a: TransportStream = TransportStream()
        var b: WriteQuota = WriteQuota(0)
        var c: ConnectOptions = ConnectOptions()
        if (b.quota == a.wq.quota) {
            println(true)
        }
        if (b.quota == c.readBufferSize) {
            println(true)
        }
        println(false)
    }
}