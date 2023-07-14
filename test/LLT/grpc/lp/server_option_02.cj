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
    let sos: ServerOptions = ServerOptions()
    let so = chainStreamInterceptor(Array<StreamServerInterceptor>())
    so.apply(sos)
    let so1 = chainUnaryInterceptor(Array<UnaryServerInterceptor>())
    so1.apply(sos)
    let so2 = connectionTimeout(Duration.second*(120))
    so2.apply(sos)
    let so3 = customCodec(BaseCodec())
    so3.apply(sos)
    let so4 = headerTableSize(60)
    so4.apply(sos)
    let so5 = inTapHandle(ServerInHandle())
    so5.apply(sos)

    let so6 = initialConnWindowSize(100)
    so6.apply(sos)
    let so7 = setInitialWindowSize(100)
    so7.apply(sos)
    let so8 = keepaliveEnforcementPolicy(EnforcementPolicy())
    so8.apply(sos)
    let so9 = keepaliveParams(ServerParameters())
    so9.apply(sos)

    let time: Duration = Duration.nanosecond*(10)
    let so9_1 = keepaliveParams(ServerParameters(time: time))
    so9_1.apply(sos)

    let so10 = maxConcurrentStreams(100)
    so10.apply(sos)

    let so11 = maxHeaderListSize(100)
    so11.apply(sos)
    let so12 = maxMsgSize(100)
    so12.apply(sos)
    let so13 = maxRecvMsgSize(1024)
    so13.apply(sos)
    let so14 = maxSendMsgSize(1024)
    so14.apply(sos)
    let so15 = numStreamWorkers(1024)
    so15.apply(sos)

    let so16 = readBufferSize(2048)
    so16.apply(sos)
    let handler: GrpcHandler = DefaultGrpcHandler()
    let so17 = statsHandler(handler)
    so17.apply(sos)

    let so18 = streamInterceptor(StreamServerInterceptor(defaultAnySSStreamServerInfoSHToGrpcError))
    so18.apply(sos)
    let so19 = unaryInterceptor(UnaryServerInterceptor(defaultUnaryServerInterceptor))
    so19.apply(sos)
    let so20 = unknownServiceHandler(StreamHandler(defaultAnyAndServerStreamToGrpcError))
    so20.apply(sos)
    let so21 = writeBufferSize(1024)
    so21.apply(sos)
    println("end")
    
    return 0
}

public func defaultUnaryServerInterceptor(any: Any, ss: UnaryServerInfo, sh: UnaryHandler): (Message, GrpcError) {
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
