// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*
public import protobuf.*

main (){

    var services: HashMap<String, ServiceInfoInside> = HashMap<String, ServiceInfoInside>()


    var methods: HashMap<String, MethodDesc> = HashMap<String, MethodDesc>()
    let md: MethodDesc = MethodDesc(handler: handler)
    methods.put("01", md)

    var streams: HashMap<String, StreamDesc> = HashMap<String, StreamDesc>()
    //let sd: ServiceDesc = ServiceDesc(handlerType: 0, metadata: 0)
    streams.put("02", StreamDesc())

    let si: ServiceInfoInside = ServiceInfoInside(methods: methods, streams: streams)

    services.put("xiaoli", si)

    var server: Server = Server(services: services)
    server.getServiceInfo()

    server = Server.newServer(Array<ServerOption>())

    server.gracefulStop()
    server.stop()

    return 0
}


func handler(_: Context, _: MessageLite, _: (MessageLite) -> GrpcError, _: ?UnaryServerInterceptor): (MessageLite, GrpcError) {
    return (C_DEFAULT_MESSAGELITE, GrpcError())
}
