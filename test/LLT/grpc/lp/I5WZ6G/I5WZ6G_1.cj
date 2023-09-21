// DEPENDENCE: ./helloworld.pb.cj ./build_data_common.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj ./build_data_common.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from std import socket.*
from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*
from std import io.*
from protobuf import protobuf.*

class ServerTest <: GreeterServer {
	// SayHello implements helloworld.GreeterServer
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = "测试server端-20220928......哈哈哈哈，测试通了！"
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~0")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1")
		println("测试server端-20220919")
		println("received: hr.name = ${hr.name}")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~2")
		println("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~3")
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

var port: UInt16 = 0
main() {

    var cla = Cla_1()
    var cla_Instance = Cla_Instance()
    var ss: ServerStream = cla_Instance.getInstanceCla_ServerStream()[0]
    try {
        ss.recvMsg(cla)
    } catch (e: Exception) {
        return 1
    }

	return 0
}

