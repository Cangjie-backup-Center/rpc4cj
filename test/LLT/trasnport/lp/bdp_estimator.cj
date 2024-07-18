// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.collection.*
public import std.time.*

main (){
    let bdpLimit: UInt32 = (1 << 20) * 16
    BdpEstimator(isSent: true)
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