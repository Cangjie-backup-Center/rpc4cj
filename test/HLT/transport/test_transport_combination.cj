//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj ../utils_test/build_data_common.cj

public import std.io.*
public import std.socket.*
public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.http2.frame.*
public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.buffer.*
public import std.sync.*
public import std.time.*
public import protobuf.*
public import std.collection.*
@Test
public class TransportTest {
    var cla=Cla_Instance()
    var tag:Int64 = 0

    @TestCase
    func testTransport_01():Unit{
        var stream =cla.getInstanceCla_Stream()
        var md:HashMap<String, Array<String>> = HashMap<String, Array<String>>([("md_1",Array<String>(["str_1","杀了我吧"]))])
        // public func headerAddMD(md: HashMap<String, Array<String>>): Unit
        try{
            stream.headerAddMD(md)
        }catch(e1:Exception){
            tag = 1
        }
        md.clear()
        try{
            stream.headerAddMD(md)
        }catch(e2:Exception){
            // println("e2:${e2}")
            tag = 2
        }
        let mhf: MetaHeadersFrame = MetaHeadersFrame()
        let _: Array<HeaderField> = mhf.pseudoFields()
        mhf.fields = Array<HeaderField>([HeaderField(":status", "200"), HeaderField(":method", "post")])
        // public func isPseudo(hf: HeaderField): Bool 
        var res:Bool = isPseudo(mhf.fields[0])
        @Assert(res,true)
        res = hasPadded(UInt8(8))
        @Assert(res,true)
        // public func isWhitelistedHeader(hdr: String): Bool
        res = isWhitelistedHeader(":method")
        @Assert(res,false)
        // public func realReplenish(n: Int64): Unit {
        let ins_2:WriteQuota = WriteQuota(32)
        ins_2.realReplenish(12)

        let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(TcpSocket("127.0.0.1", 0)))
        let framer: Framer = Framer(conn, 1024)
        var tuple_1: (Array<UInt8>, GrpcError) = (Array<UInt8>(),GrpcError())
        // public func writeSettings(settings: HashMap<UInt16, UInt32>): (Array<UInt8>, GrpcError)
        var settings: HashMap<UInt16, UInt32> = HashMap<UInt16, UInt32>([(UInt16(16), UInt32(32))])
        tuple_1 = framer.writeSettings(settings)
         @Assert(tuple_1[0].toString(),"[0, 0, 6, 4, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 32]")
        // public func writeSettingsAck(): (Array<UInt8>, GrpcError)
        tuple_1 = framer.writeSettingsAck()
        @Assert(tuple_1[0].toString(),"[0, 0, 0, 4, 1, 0, 0, 0, 0]")
        var outStream:OutStream = OutStream(id:23,state:-1)
        try{
            outStream.deleteSelf()
        }catch(e3:Exception){
            // println("e3:${e3}")
            tag = 3
        }
        // public func writePendingHeaders(stream: Stream): Unit  
        let serverHandlerTransport:ServerHandlerTransport = ServerHandlerTransport()
        try{
            serverHandlerTransport.writePendingHeaders(stream)
        }catch(e4:Exception){
            // println("e4:${e4}")
            tag = 4
        }
        // public func writeCommonHeaders(stream: Stream): Unit
        try{
            serverHandlerTransport.writeCommonHeaders(stream)
        }catch(e5:Exception){
            println("e5:${e5}")
            tag = 5
        }
         try{
            // public func defaultStringToUnit(str: String): Unit {}
            defaultStringToUnit("str_1")
        }catch(e6:Exception){
            println("e6:${e6}")
            tag = 6
        }
        
        @Assert(tag,0)
    }

}
