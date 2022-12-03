// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from std import collection.*


main (){

    let conn: GRPCConnSocket = GRPCConnSocket(SocketConn(Socket(TCP, "127.0.0.1", 0)))
    let writer: BufWriter = BufWriter(4096, conn, directReadWrite: false)
    writer.directReadWrite = false
    //let framer: Framer = Framer(conn, 1024)
    let framer: Framer = Framer(ByteArrayStream(), writer)

    var ss: HashMap<Int64, UInt32> = HashMap<Int64, UInt32>()
    ss.put(4, 6)
    let s: IncomingSettings = IncomingSettings(ss: ss)

    var list: ItemList<CbItem> = ItemList<CbItem>()
    list.append(s)
    list.append(testabc())
    list.append(DefaultCbItem())
    var cbuf: ControlBuffer = ControlBuffer(list: list)

    let os: OutStream = OutStream(state: 2)
    var estdStreams: HashMap<UInt32, OutStream> = HashMap<UInt32, OutStream>()
    estdStreams.put(2, os)


    var itl: ItemList<Any> = ItemList<Any>()
    let df: DataFrameCbItem = DataFrameCbItem(streamID: 3,
                          endStream: false,
                          h: Array<UInt8>(),
                          d: Array<UInt8>(),
                          onEachWrite: defaultUnitToUnit)
    itl.append(df)
    //itl.append(IncomingWindowUpdate())
    //itl.append(DefaultCbItem())
    //itl.append(testabc())
    let os1: OutStream = OutStream (id: 1, state: 0, itl: itl,
                bytesOutStanding: 0, wq: WriteQuota(),
                next: None, prev: None, isNone: false)
    let os2: OutStream = OutStream(next: os1)
    let activeStreams: OutStreamList = OutStreamList(head: os2)


    let lw0: LoopyWriter = LoopyWriter.newLoopyWriter(100, framer, cbuf, BdpEstimator())
    let lw: LoopyWriter = LoopyWriter(cbuf: cbuf, sendQuota: 0,
                                        estdStreams: estdStreams,
                                        activeStreams: activeStreams,
                                        framer: framer,
                                        draining: true)
    var err: GrpcError = lw.run()
    println("err.getError() = ${err.getError()}")
    if (err.isNull()) {
        println(-1)
        return -1
    }

    let lw2: LoopyWriter = LoopyWriter(cbuf: cbuf, sendQuota: 0,
                                        estdStreams: estdStreams,
                                        activeStreams: activeStreams,
                                        framer: framer,
                                        draining: true)
    err = lw2.run()
    println("err.getError() = ${err.getError()}")
    if (err.isNull()) {
        println(-1)
        return -1
    }

    return 0
}

public class testabc <: CbItem {
    public func isTransportResponseFrame(): Bool {
        return false
    }
}

