// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*

main (){
    var stats: RPCStats = Begin()
    var flag: Bool = stats.isClient()
    stats.isRPCStats()
    if (flag) {
        return -1
    }

    let stats2: RPCStats = InPayload(payload: 0)
    flag = stats2.isClient()
    stats2.isRPCStats()
    if (flag) {
        return -1
    }
    
    let stats3: RPCStats = InHeader(client: false)
    flag = stats3.isClient()
    stats3.isRPCStats()
    if (flag) {
        return -1
    }

    let stats4: RPCStats = OutHeader(client: false)
    flag = stats4.isClient()
    stats4.isRPCStats()
    if (flag) {
        return -1
    }

    stats = OutPayload(payload: 0)
    flag = stats.isClient()
    stats.isRPCStats()
    if (flag) {
        return -1
    }
    stats = OutPayload.getOutPayload(false, 0, Array<UInt8>(), Array<UInt8>(), DateTime.now())
    flag = stats.isClient()
    stats.isRPCStats()
    if (flag) {
        return -1
    }

    let stats0: RPCStats = OutTrailer(client: false)
    flag = stats0.isClient()
    stats0.isRPCStats()
    if (flag) {
        return -1
    }

    stats = End(client: false)
    flag = stats.isClient()
    stats.isRPCStats()
    if (flag) {
        return -1
    }

    var cs: ConnStats = ConnBegin()
    flag = cs.isClient()
    cs.isConnStats()
    if (flag) {
        return -1
    }

    cs = ConnEnd()
    flag = cs.isClient()
    cs.isConnStats()
    if (flag) {
        return -1
    }
    
    return 0
}