// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*
from protobuf import protobuf.*

main (){
    chainStreamInterceptor(Array<StreamServerInterceptor>())
    chainUnaryInterceptor(Array<UnaryServerInterceptor>())
    connectionTimeout(Duration.second(120))
    customCodec(BaseCodec())
    headerTableSize(60)
    inTapHandle(ServerInHandle())
    initialConnWindowSize(100)
    setInitialWindowSize(100)
    keepaliveEnforcementPolicy(EnforcementPolicy())
    keepaliveParams(ServerParameters())
    maxConcurrentStreams(100)
    maxHeaderListSize(100)
    maxMsgSize(100)
    maxRecvMsgSize(1024)
    maxSendMsgSize(1024)
    numStreamWorkers(1024)
    readBufferSize(2048)
    let handler: GrpcHandler = DefaultGrpcHandler()
    statsHandler(handler)

    streamInterceptor(StreamServerInterceptor(defaultAnySSStreamServerInfoSHToGrpcError))
    unaryInterceptor(UnaryServerInterceptor(defaultUnaryServerInterceptor))
    unknownServiceHandler(StreamHandler(defaultAnyAndServerStreamToGrpcError))
    writeBufferSize(1024)
    
    return 0
}

public func defaultUnaryServerInterceptor(any: Any, ss: UnaryServerInfo, sh: UnaryHandler): (MessageLite, GrpcError) {
    return (C_DEFAULT_MESSAGELITE, GrpcError())
}

public func defaultAnySSStreamServerInfoSHToGrpcError(any: Any, ss: ServerStream, ssi: StreamServerInfo, sh: StreamHandler): GrpcError {
    return GrpcError()
}

public class DefaultGrpcHandler <: GrpcHandler {

    public func tagRPC(info: RPCTagInfo): Unit{}

    public func handleRPC(stats: RPCStats): Unit{}

    public func tagConn(ctInfo: ConnTagInfo): Unit{}

    public func handleConn(cs: ConnStats): Unit{}
}
