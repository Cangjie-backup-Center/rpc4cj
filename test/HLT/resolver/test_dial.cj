//3rd_party_lib:rpc4cj/build/rpc4cj
//3rd_party_lib:rpc4cj/protobuf
//dependence:../utils_test/server_test_base.cj   

public import std.io.*
public import std.socket.*
public import rpc4cj.buffer.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import rpc4cj.http2.frame.*
public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.buffer.*
public import std.sync.*
public import std.time.*
public import protobuf.*
public import std.collection.*
public import rpc4cj.resolver.*
public import rpc4cj.resolver.manual.*
public import rpc4cj.resolver.dns.*

public import rpc4cj.grpc.ClientConn as grpcClientConn

/* 
    public func withResolvers(rs: resolver.Builder): DialOption
    public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
    public func setDefaultScheme(scheme: String)：Unit
    public func newBuilderWithScheme(scheme: String): Resolver
    public func initialState(s: resolverState) 
*/

var respStr="Hello >> "
class SubGreeterServer <: GreeterServer {
	public func SayHello(hr: HelloRequest): (HelloReply, GrpcError) {
		let hy: HelloReply = HelloReply()
		hy.message = respStr + hr.name
		return (hy, GrpcError())
	}
	public func mustEmbedUnimplementedGreeterServer() {}
}

@Test
public class GRPCResolverTest {
    var returnCode: Int16 = 0
    var port: UInt16 = 0
	let server: Server = Server()
    var req = HelloRequest()
    var resp = HelloReply()

    let ss: TcpServerSocket = TcpServerSocket(bindAt: port)
    var ss2 = ss.bind()
    let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

    @TestCase
    func testDial01():Unit{
        port = portTrans(ss.localAddress.port)
        registerGreeterServer(server, SubGreeterServer())
		spawn{ =>
			server.serve(lis)
		}
		sleep(Duration.second)
        req.name = "World"

        var r:ManualResolver = newBuilderWithScheme("test")
        register(r)  // public func register(b: Builder): Unit
        // println("schemeName::> ${schemeName}")
        setDefaultScheme("test")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
        r.initialState(s)
        var dialOption =  ArrayList<DialOption>()
        dialOption.append(withResolvers(r))
		// public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
         try {
            var con:grpcClientConn = dial("test:///hello", dialOption) 
            con.invoke("/helloworld.Greeter/SayHello", req, resp)  // https://gitee.com/HW-PLLab/grpc/issues/I62WBX?from=project-issue
            var state:ConState = con.getState()
            // println("state :: > ${state.toString()}")
            @Assert(state.toString(),"IDLE")
            r.close()
        } catch (e1: Exception) {
            println("e1:>> ${e1}")
            returnCode = 1
        }
        @Assert(resp.toString().contains("Hello >> World") ,true)
        @Assert(returnCode ,0)
    }
    
    @TestCase
    func testDial02():Unit{
        returnCode = 0
        port = portTrans(ss.localAddress.port)
        registerGreeterServer(server, SubGreeterServer())
		spawn{ =>
			server.serve(lis)
		}
		sleep(Duration.second)
        req.name = "World"

        var r:ManualResolver = newBuilderWithScheme("passthrough")
        register(r)  // public func register(b: Builder): Unit
        // println("schemeName::> ${schemeName}")
        setDefaultScheme("passthrough")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
        r.initialState(s)
        var dialOption =  ArrayList<DialOption>()
        dialOption.append(withResolvers(r))
		// public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
         try {
            var con:grpcClientConn = dial("passthrough:///hello", dialOption) 
            con.invoke("/helloworld.Greeter/SayHello", req, resp)  // https://gitee.com/HW-PLLab/grpc/issues/I62WBX?from=project-issue
            var state:ConState = con.getState()
            @Assert(state.toString(),"IDLE")
            r.close()
        } catch (e1: Exception) {
            println("e1:>> ${e1}")
            returnCode = 1
        }
		@Assert(resp.toString().contains("Hello >> World") ,true)

        @Assert(returnCode ,0)
    }

    @TestCase
    func testDial03():Unit{
        returnCode = 0
        port = portTrans(ss.localAddress.port)
        registerGreeterServer(server, SubGreeterServer())
		spawn{ =>
			server.serve(lis)
		}
		sleep(Duration.second)
        req.name = "World"

        var r:ManualResolver = newBuilderWithScheme("dns")
        register(r)  // public func register(b: Builder): Unit
        // println("schemeName::> ${schemeName}")
        setDefaultScheme("dns")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolverState(address: list)
        r.initialState(s)
        var dialOption =  ArrayList<DialOption>()
        dialOption.append(withResolvers(r))
		// public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
         try {
            var con:grpcClientConn = dial("dns:///within dns", dialOption) 
            con.invoke("/helloworld.Greeter/SayHello", req, resp)  // https://gitee.com/HW-PLLab/grpc/issues/I62WBX?from=project-issue
            var state:ConState = con.getState()
            @Assert(state.toString(),"IDLE")
            r.close()
        } catch (e1: Exception) {
            println("e1:>> ${e1}")
            returnCode = 1
        }
		
        @Assert(resp.toString().contains("Hello >> World") ,true)
        @Assert(returnCode ,0)
    }

}
