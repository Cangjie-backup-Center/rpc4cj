// DEPENDENCE: ./helloworld.pb.cj
// EXEC: cjc %import-path %L %l %f ./helloworld.pb.cj  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*

main (){

    let hy: HelloReply = HelloReply()
    hy.message = "server-20220929......123456789！"
    let (data, data2, data3, err): (ArrayList<Byte>, ArrayList<Byte>, ArrayList<Byte>, GrpcError) = prepareMsg(hy, BaseCodec())

    return 0
}