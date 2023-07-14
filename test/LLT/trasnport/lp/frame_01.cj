// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*

from std import socket.*
from std import io.*

main (){

    let frame: Frame = Frame(10, 1, 0, 1)
    let str: String = frame.toString()
    if (!str.contains("length = 10")) {
        println(-1)
        return -1
    }

    let arr: Array<UInt8> = Array<UInt8>([1, 0, 98, 97])
    let dataFrame: GrpcDataFrame = GrpcDataFrame(10, 1, 1, arr, 0)
    if (!dataFrame.streamEnded() || dataFrame.payload.size <= 0) {
        println(-2)
        return -2
    }

    let hf: GrpcHeadersFrame = GrpcHeadersFrame(10, 1, 1, arr)
    hf.setPriority(2, false, 4)
    if (!hf.streamEnded() || hf.headersEnded() || hf.hasPriority()) {
        println(-3)
        return -3
    }
    if (hf.streamDependency != 2 || hf.weight != 4 || hf.exclusive) {
        println(-4)
        return -4
    }

    let pf: GrpcPriorityFrame = GrpcPriorityFrame(10, 1, 2, false, 4)
    if (pf.streamDependency != 2 || pf.weight != 4 || pf.exclusive) {
        println(-5)
        return -5
    }

    let rst: GrpcRSTStreamFrame = GrpcRSTStreamFrame(10, 1, 0)
    if (rst.errCode != 0) {
        println(-6)
        return -6
    }

    let arr2: Array<UInt8> = Array<UInt8>([0, 1, 0, 0, 0, 97])
    let sf: GrpcSettingsFrame = GrpcSettingsFrame(6, 1, arr2)
    if (!sf.isAck() || sf.payload.size <= 0) {
        println(-7)
        return -7
    }
    sf.setParameter(1, 1)
    sf.setParameter(2, 2)
    sf.setParameter(3, 3)
    sf.setParameter(4, 4)
    sf.setParameter(5, 5)
    sf.setParameter(6, 6)
    let str2: String = sf.toString()
    if (!str2.contains("[Settings:")) {
        println(-8)
        return -8
    }
    try {
        sf.setParameter(8, 10)
    } catch (e: Exception) {
        println("测试异常！")
    }
    try {
        sf.getParameter(8)
    } catch (e: Exception) {
        println("测试异常！")
    }

    let ppf: GrpcPushPromiseFrame = GrpcPushPromiseFrame(10, 1, 1, arr, 5, 5)
    if (ppf.headersEnded() || ppf.payload.size <= 0 || ppf.promiseID != 5) {
        println(-8)
        return -8
    }

    try {
        let pingFrame0: GrpcPingFrame = GrpcPingFrame(0, 0, arr)
    } catch (e: Exception) {
        println("测试异常！")
    }

    let pingFrame: GrpcPingFrame = GrpcPingFrame(0)
    if (pingFrame.isAck() || pingFrame.payload.size <= 0) {
        println(-9)
        return -9
    }

    let gaf: GrpcGoAwayFrame = GrpcGoAwayFrame(10, 1, 0)
    if (gaf.errCode != 0 || gaf.lastStreamID != 1 || gaf.payload.size != 0) {
        println(-10)
        return -10
    }

    let cf: GrpcContinuationFrame = GrpcContinuationFrame(10, 0, 1, arr)
    if (cf.headersEnded() || cf.payload.size <= 0) {
        println(-11)
        return -11
    }

    let ukf: UnknownFrame = UnknownFrame()
    if (ukf.payload.size != 0) {
        println(-12)
        return -12
    }
    println("end")

    return 0
}