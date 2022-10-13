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

    PayloadInfo(10)
    var err: GrpcError = toRPCErr(GrpcError())
    if (!err.isNull()) {
        println(-1)
        return -1
    }

    err = toRPCErr(EOFError())
    if (err.isNull()) {
        println(-2)
        return -2
    }

    err = toRPCErr(ConnectionError())
    if (err.isNull()) {
        println(-3)
        return -3
    }

    err = toRPCErr(NewStreamError())
    if (err.isNull()) {
        println(-4)
        return -4
    }

    err = toRPCErr(ErrFrameTooLarge)
    if (err.isNull()) {
        println(-5)
        return -5
    }


    return 0
}