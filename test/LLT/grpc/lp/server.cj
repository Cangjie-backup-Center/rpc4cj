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
    let res: HashMap<String, ServiceInfo> = server.getServiceInfo()

    server = Server.newServer(Array<ServerOption>())

    server.gracefulStop()
    server.stop()

    return 0
}


func handler(any: MessageLite, sd: (MessageLite) -> GrpcError, us: ?UnaryServerInterceptor): (MessageLite, GrpcError) {
    return (C_DEFAULT_MESSAGELITE, GrpcError())
}
