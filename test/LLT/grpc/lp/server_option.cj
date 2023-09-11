// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import collection.*
from std import time.*
from protobuf import protobuf.*

main (){
    chainStreamInterceptor(Array<StreamServerInterceptor>())
    chainUnaryInterceptor(Array<UnaryServerInterceptor>())
    connectionTimeout(Duration.second*(120))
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

public func defaultUnaryServerInterceptor(_: Any, _: UnaryServerInfo, _: UnaryHandler): (MessageLite, GrpcError) {
    return (C_DEFAULT_MESSAGELITE, GrpcError())
}

public func defaultAnySSStreamServerInfoSHToGrpcError(_: Any, _: ServerStream, _: StreamServerInfo, _: StreamHandler): GrpcError {
    return GrpcError()
}

public class DefaultGrpcHandler <: GrpcHandler {

    public func tagRPC(_: RPCTagInfo): Unit{}

    public func handleRPC(_: RPCStats): Unit{}

    public func tagConn(_: ConnTagInfo): Unit{}

    public func handleConn(_: ConnStats): Unit{}
}
