// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import collection.*
from std import time.*

main (){
    let bdpLimit: UInt32 = (1 << 20) * 16
    let be0: BdpEstimator = BdpEstimator(isSent: true)
    let be: BdpEstimator = BdpEstimator(bdp: bdpLimit, isSent: true)
    be.timesnap(Array<UInt8>())
	if (be.add(10)) {
		println(-1)
		return -1
	}

	let be2: BdpEstimator = BdpEstimator(bdp: 10, isSent: true)
	if (be2.add(10)) {
		println(-2)
		return -2
	}
    return 0
}