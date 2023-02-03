
public  class Cla_1 <:  Message & TypedMessage<HelloRequest> {
   public var name = ""
    public var unknownFields = ArrayList<MessageUnknownField>()

    public prop let size: Int64 { get() {
        var i_tmp = 0
        if (!name.isEmpty()) { i_tmp += 1 + binSize(name) }
        for (i_itmp in unknownFields) { i_tmp += i_itmp.packSize() }
        return i_tmp
    } }

    public func isEmpty(): Bool {
        name.isEmpty() &&
        unknownFields.isEmpty()
    }

    public func clear(): Unit {
        name = ""
        unknownFields.clear()
    }

    public func clone(): HelloRequest {
        let i_tmp = HelloRequest()
        i_tmp.name = name
        i_tmp.unknownFields = ArrayList(unknownFields.size) { i => unknownFields[i].clone() }
        return i_tmp
    }

    public func unpack<T>(src: T): Unit where T <: BytesReader {
        while (!src.isEmpty()) {
            let i_tmp = src.parseTag()
            match (i_tmp[0]) {
                case 1 => name = src.parseString()
                case _ => unknownFields.append(MessageUnknownField.unpack(i_tmp[0], i_tmp[1], src))
            }
        }
    }

    public func pack<T>(out: T): Unit where T <: BytesWriter {
        if (!name.isEmpty()) { out.append(10); out.packBin(name) }
        if (!unknownFields.isEmpty()) { for (i_itmp in unknownFields) { i_itmp.pack(out) } }
    }

    public func toString(): String {
        var i_tmp = StructPrinter()
        if (!name.isEmpty()) { i_tmp.append("name", name) }
        if (!unknownFields.isEmpty()) { i_tmp.append("unknownFields", unknownFields) }
        return i_tmp.done().toString()
    }

    public func packi(out: BytesWriter) { match (out) { case i_tmp: SimpleWriter => pack(i_tmp) case _ => pack(out) } }
    public func unpacki(src: BytesReader) { match (src) { case i_stmp: SimpleReader => unpack(i_stmp) case _ => unpack(src) } }

    public static func empty() { HelloRequest() }
    public static func fromBytes(src: Collection<Byte>) { let i_tmp = HelloRequest(); i_tmp.unpack(src); i_tmp }
    public static func fromBytes(src: BytesReader) { let i_tmp = HelloRequest(); i_tmp.unpacki(src); i_tmp }
}

public class  SubGrpcHandler<:GrpcHandler{
    public func tagRPC(info: RPCTagInfo): Unit{}
    public func handleRPC(stats: RPCStats): Unit{}
    public func tagConn(ctInfo: ConnTagInfo): Unit{}
    public func handleConn(cs: ConnStats): Unit{}
}

public class Cla_Instance{
    public var ins_MessageLite = Cla_1()

    public  func getInstance_ServiceInfoInside():(ServiceInfoInside,MethodDesc,StreamDesc){
        let method = getInstance_MethodDesc()
        let stream = getInstance_StreamDesc()
        let cal_Ins_ServiceInfoInside :ServiceInfoInside = ServiceInfoInside(serviceImpl:ins_MessageLite,
            methods:HashMap<String, MethodDesc>([("MethodDesc",method)]),
            streams:HashMap<String, StreamDesc>([("StreamDesc",stream)]),
            mdata:1 ,isNone:true)
        return (cal_Ins_ServiceInfoInside,method,stream)
    }

    func handlerIns(any: Message, sd: (Message) -> GrpcError, us: ?UnaryServerInterceptor): (Message, GrpcError) {
        return (ins_MessageLite, GrpcError())
    }

    public  func getInstance_MethodDesc():MethodDesc{
        let cal_Ins_MethodDesc :MethodDesc = MethodDesc(methodName:"GreeterServer/test",handler:handlerIns)
        return cal_Ins_MethodDesc
    }

    public  func getInstance_StreamDesc():StreamDesc{
        let cal_Ins_StreamDesc :StreamDesc = StreamDesc(streamName: "SayHello666",serverStreams:false,clientStreams:false,
         handler: StreamHandler(defaultAnyAndServerStreamToGrpcError),isNone:true )
        return cal_Ins_StreamDesc
    }

    public  func getInstance_UnaryServerInfo():UnaryServerInfo{
        let cal_Ins_UnaryServerInfo :UnaryServerInfo = UnaryServerInfo(server: "SayHello666",fullMethod:"false" )
        return cal_Ins_UnaryServerInfo
    }

    func unaryHandlerIns(any: Any): (Any, GrpcError) {
        return (ins_MessageLite, GrpcError())
    }

    public  func getInstance_UnaryHandler():UnaryHandler{
        //init(f: (Any) -> (Any, GrpcError))
        let cal_Ins_UnaryHandler :UnaryHandler = UnaryHandler(unaryHandlerIns)
        return cal_Ins_UnaryHandler
    }

    func funcIns_1(any:Any,unaryServerInfo:UnaryServerInfo, unaryHandler:UnaryHandler): (Message, GrpcError) {
        return (ins_MessageLite, GrpcError())
    }

    public  func getInstance_UnaryServerInterceptor():UnaryServerInterceptor{
        //init(f: (Any, UnaryServerInfo, UnaryHandler) -> (Message, GrpcError))
        let cal_Ins_UnaryServerInterceptor :UnaryServerInterceptor = UnaryServerInterceptor(funcIns_1)
        return cal_Ins_UnaryServerInterceptor
    }

    func funcIns_StreamServerInterceptor(any:Any,serverStream:ServerStream, streamServerInfo:StreamServerInfo ,streamHandler:StreamHandler): GrpcError {
        return GrpcError()
    }

    public  func getInstance_StreamServerInterceptor():StreamServerInterceptor{
        //init(f: (Any, ServerStream, StreamServerInfo, StreamHandler) -> GrpcError)
        let cal_Ins_StreamServerInterceptor :StreamServerInterceptor = StreamServerInterceptor(funcIns_StreamServerInterceptor)
        return cal_Ins_StreamServerInterceptor
    }

    public  func getInstance_ServiceDesc():ServiceDesc{
        let ins_1:Array<MethodDesc> = Array<MethodDesc>([getInstance_MethodDesc()])
        let ins_2:Array<StreamDesc> = Array<StreamDesc>([getInstance_StreamDesc()])
        let cal_Ins_ServiceDesc :ServiceDesc = ServiceDesc(serviceName:"grpc_test",handlerType:"handlerType",methods:ins_1,streams:ins_2,metadata:"metadata")
        return cal_Ins_ServiceDesc
    }

    public  func getInstance_MethodInfo():MethodInfo{
        let cal_Ins_MethodInfo :MethodInfo = MethodInfo(name:"MethodInfo",isClientStream:true,isServerStream:true)
        return cal_Ins_MethodInfo
    }

    public  func getInstance_ServiceInfo():ServiceInfo{
        let cal_Ins_ServiceInfo :ServiceInfo = ServiceInfo(methods:Array<MethodInfo>([getInstance_MethodInfo()]),metadata:"metadata")
        return cal_Ins_ServiceInfo
    }

    public  func getInstance_ServerOptions():ServerOptions{
        let ins_1:UnaryServerInterceptor = getInstance_UnaryServerInterceptor()
        let ins_2:StreamServerInterceptor = getInstance_StreamServerInterceptor()
        let cal_Ins_ServerOptions :ServerOptions = ServerOptions(unaryInt:Some(ins_1),
            streamInt:Some(ins_2),
            chainUnaryInts:ArrayList<UnaryServerInterceptor>([ins_1,ins_1]),
            chainStreamInts:ArrayList<StreamServerInterceptor>([ins_2,ins_2]),
            inTapHandle:getInstanceCla_ServerInHandle(),
            statsHandlers:ArrayList<GrpcHandler>([SubGrpcHandler()]),
            maxConcurrentStreams:256, maxReceiveMessageSize:256 ,maxSendMessageSize:256,
            unknownStreamDesc:getInstance_StreamDesc(),
            keepaliveParams:getInstanceCla_ServerParameters(),
            keepalivePolicy:getInstanceCla_EnforcementPolicy(),
            initialWindowSize:100 , initialConnWindowSize: 100, writeBufferSize:256,readBufferSize:256,
            connectionTimeout:Duration.second(10),
            maxHeaderListSize:256,headerTableSize:256, numServerWorkers:256 )

        return cal_Ins_ServerOptions
    }

    //FFFFFFFF
    public func getInstanceCla_GRPCServerSocket():(GRPCServerSocket,GRPCServer){
        var gserver=getInstanceCla_GRPCServer()
        return (GRPCServerSocket(gserver[0]),gserver[0])
    }
    public func getInstanceCla_GRPCServer():(GRPCServer,SocketServer){
        var serversocket=SocketServer(SocketNet.TCP,"127.0.0.1",0)
        var grpcserver=GRPCServer.GrpcSocketS(serversocket)
        return (grpcserver,serversocket)
    }
    public func getInstanceCla_GRPCConnSocket():(GRPCConnSocket,GRPCConn){
        var conn=getInstanceCla_GRPCConn()[0]
        var grpcconnsocket=GRPCConnSocket(conn)
        return (grpcconnsocket,conn)
    }
    public func getInstanceCla_GRPCConn():(GRPCConn,Socket){
        var socket=Socket(SocketNet.TCP,"127.0.0.1",0)
        var grpcconn=GRPCConn.SocketConn(socket)
        return (grpcconn,socket)
    }
    public func getInstanceCla_ServerInHandle():ServerInHandle{
        var f={a:String => return getInstanceCla_GrpcError()}
        var serverInHandle=ServerInHandle(f)
        return serverInHandle
    }
    public func getInstanceCla_GrpcError():GrpcError{
        var grpcerror=GrpcError(UInt32(345),"this is grpcerror")
        return grpcerror
    }
    public func getInstanceCla_ServerParameters():ServerParameters{
        var maxConnectionIdleValue=Duration.microsecond(234)
        var maxConnectionAgeValue=Duration.microsecond(235)
        var maxConnectionAgeGraceValue=Duration.microsecond(236)
        var timeValue=Duration.hour(2)
        var timeoutValue=Duration.microsecond(2380000)
        var serverParameters=ServerParameters(maxConnectionIdle:maxConnectionIdleValue,
        maxConnectionAge:maxConnectionAgeValue,maxConnectionAgeGrace:maxConnectionAgeGraceValue,
        time:timeValue,timeout:timeoutValue)
        return serverParameters
    }
    public func getInstanceCla_EnforcementPolicy():EnforcementPolicy{
        var minTimeValue=Duration.minute(55)
        var permitWithoutStreamValue=true
        var enforcementPolicy=EnforcementPolicy(minTime:minTimeValue,permitWithoutStream:permitWithoutStreamValue)
        return enforcementPolicy
    }

    public func getInstanceCla_ServerTransport():ServerTransport{
        let cal_Ins_ServerTransport:ServerTransport= ServerHandlerTransport()
        return  cal_Ins_ServerTransport
    }

    public func getInstanceCla_ServerConfig():ServerConfig{
        var serverConfig=ServerConfig(maxStreams:UInt32(1),
                                    connectionTimeout:Duration.second(60),
                                    inTapHandle:getInstanceCla_ServerInHandle(),
                                    statsHandlers:ArrayList<GrpcHandler>([SubGrpcHandler(),SubGrpcHandler()]),
                                    keepaliveParams:getInstanceCla_ServerParameters(),
                                    keepalivePolicy:getInstanceCla_EnforcementPolicy(),
                                    initialWindowSize:Int32(2),
                                    initialConnWindowSize:Int32(3),
                                    writeBufferSize:Int64(4),
                                    readBufferSize:Int64(5),
                                    maxHeaderListSize:UInt32(6),
                                    headerTableSize:UInt32(7))
        return serverConfig
    }

    public func getInstanceCla_Server():(grpc.Server,GRPCServerSocket,ServiceInfoInside){
        let ins_1:GRPCServerSocket = getInstanceCla_GRPCServerSocket()[0]
        let ins_2:ServerTransport = getInstanceCla_ServerTransport()
        let ins_3:ServiceInfoInside = getInstance_ServiceInfoInside()[0]
        let cal_Ins_Server = grpc.Server(lis:HashMap<GRPCServerSocket, Bool>([(ins_1,true),(ins_1,false)]),
            conns:HashMap<String, HashMap<ServerTransport, Bool>>([("conns",HashMap<ServerTransport,Bool>([(ins_2,true)]))]),
            services:HashMap<String, ServiceInfoInside>([("ServiceInfoInside",ins_3)]) )
        return (cal_Ins_Server,ins_1,ins_3)
    }

    public func getInstanceCla_Stream():Stream{
        var serverTransport=getInstanceCla_ServerTransport()
        var stValue:Option<ServerTransport>=Some(serverTransport)
        var fcValue=InFlow(UInt32(196))
        var stream=Stream(id:UInt32(197),method:"198",recvCompress:"199",st:stValue,fc:fcValue,contentSubtype:"200",isNone:true)
        return stream
    }

    public func getInstanceCla_ServerStream():(ServerStream,Parser){
        let ins_1:Parser = Parser(r:ByteArrayStream(64),header:Array<UInt8>(10, item: 1))
        let cal_Ins_ServerStream:ServerStream = ServerStream(stss:getInstanceCla_ServerTransport(),stream:getInstanceCla_Stream(),parser:ins_1,
            maxReceiveMessageSize:512,maxSendMessageSize:256,statsHandler:Array<GrpcHandler>([SubGrpcHandler()]))
        return (cal_Ins_ServerStream,ins_1)
    }

    public func getInstanceCla_StreamServerInfo():StreamServerInfo{
        return StreamServerInfo(fullMethod:"StreamServerInfo1",isClientStream:true,isServerStream:true)
    }

    public func getInstanceCla_StreamHandler():StreamHandler{
        var f={a:Any,b:ServerStream => return getInstanceCla_GrpcError()}
        return StreamHandler(f)
    }

    public func getInstanceCla_Peer():Peer{
        var socketAddress=SocketAddress("192.168.0.1",UInt16(5001))
        var authInfo=getInstanceCla_AuthInfo()
        var authInfoValue:Option<AuthInfo>=Some(authInfo)
        var peer=Peer(addr:socketAddress,authInfo:authInfoValue)
        return peer
    }

    public func getInstanceCla_AuthInfo():AuthInfo{
        var authInfo=Info(getInstanceCla_CommonAuthInfo())
        return authInfo
    }

    public func getInstanceCla_CommonAuthInfo():CommonAuthInfo{
        return CommonAuthInfo()
    }

    public func getInstanceCla_ConnEnd():ConnEnd{
        return ConnEnd(client:true)
    }

    public func getInstanceCla_ConnBegin():ConnBegin{
        return ConnBegin(client:true)
    }

    public func getInstanceCla_End():End{
        return End(client:true,error:getInstanceCla_GrpcError())
    }

    public func getInstanceCla_OutTrailer():OutTrailer{
        return OutTrailer(client:true,wireLength:1000,trailer:HashMap<String, Array<String>>([("1",Array<String>(["1","2","3"]))]))
    }

    public func getInstanceCla_OutHeader():OutHeader{
        return OutHeader(client:true,compression:"1000",header:HashMap<String, Array<String>>([("1",Array<String>(["1","2","3"]))]),fullMethod:"1001",remoteAddr:SocketAddress("192.168.0.1",UInt16(5001)),localAddr:SocketAddress("192.168.0.1",UInt16(5001)))
    }

    public func getInstanceCla_OutPayload():OutPayload{
        return OutPayload(client:true,payload:"1000",data:Array<UInt8>([1,2,3,4]),length:5,wireLength:10,sentTime:Time.now())
    }

    public func getInstanceCla_InTrailer():InTrailer{
        return InTrailer(client:true,wireLength:1000,trailer:HashMap<String, Array<String>>([("1",Array<String>(["1","2","3"]))]))
    }

    public func getInstanceCla_InHeader():InHeader{
        return InHeader(client:true,wireLength:1000,compression:"1000",header:HashMap<String, Array<String>>([("1",Array<String>(["1","2","3"]))]),fullMethod:"1001",remoteAddr:SocketAddress("192.168.0.1",UInt16(5001)),localAddr:SocketAddress("192.168.0.1",UInt16(5001)))
    }

    public func getInstanceCla_InPayload():InPayload{
        return InPayload(client:true,payload:"1000",data:Array<UInt8>([1,2,3,4]),length:5,wireLength:10,recvTime:Time.now())
    }

    public func getInstanceCla_Begin():Begin{
        return Begin(client:true,failFast:true,isClientStream:true,isServerStream:true,isTransparentRetryAttempt:true)
    }

    public func getInstanceCla_RPCTagInfo():RPCTagInfo{
        return RPCTagInfo(fullMethodName:"true",failFast:true)
    }

    public func getInstanceCla_ConnTagInfo():ConnTagInfo{
        return ConnTagInfo(remoteAddr:SocketAddress("192.168.0.1",UInt16(5001)),localAddr:SocketAddress("192.168.0.1",UInt16(5001)))
    }

    public func getInstanceCla_MetaData():MetaData{
        return MetaData(HashMap<String,ArrayList<String>>([("cla_MetaData",ArrayList<String>(["str_data","come on"]))]))
    }


}


public class SubPerRPCCredentials <: PerRPCCredentials {
    public func getRequestMetadata(uri: ArrayList<String>): (HashMap<String, String>) {
        return HashMap<String, String>()
    }

    public func requireTransportSecurity(): Bool {
        false
    }

}

public class SubDialOption <: DialOption {
    var f={a:DialOptions => return ()}
    public func apply(dos: DialOptions) {
        f(dos)
    }
}   