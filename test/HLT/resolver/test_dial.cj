//3rd_party_lib:grpc/build/grpc
//3rd_party_lib:grpc/ci_lib/http2
//3rd_party_lib:grpc/lib
//3rd_party_lib:grpc/ci_lib/json
//3rd_party_lib:grpc/ci_lib/cryptocj
//3rd_party_lib:grpc/protobuf
//dependence:../utils_test/server_test_base.cj   

from std import io.*
from std import socket.*
from grpc import buffer.*
from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from http2 import frame.*
from http2 import hpack.*
from http2 import buffer.*
from std import sync.*
from std import time.*
from protobuf import protobuf.*
from json import json.*
from std import collection.*
from grpc import resolver.*
from grpc import resolver.manual.*
from grpc import resolver.dns.*

/* 
    public func withResolvers(rs: resolver.Builder): DialOption
    public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
    public func setDefaultScheme(scheme: String)：Unit
    public func newBuilderWithScheme(scheme: String): Resolver
    public func initialState(s: resolver.State) 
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

    let ss: SocketServer = SocketServer(TCP, "127.0.0.1", port)
    let lis: GRPCServerSocket = GRPCServerSocket(GrpcSocketS(ss))

    @TestCase
    func testDial01():Unit{
        port = ss.port
        registerGreeterServer(server, SubGreeterServer())
		spawn{ =>
			var aa :GrpcError = server.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
        req.name = "World"

        var r:ManualResolver = newBuilderWithScheme("test")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        setDefaultScheme("test")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)
        var dialOption =  ArrayList<DialOption>()
        dialOption.append(withResolvers(r))
		// public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
         try {
            var con:grpc.ClientConn = dial("test:///hello", dialOption) 
            con.invoke("/helloworld.Greeter/SayHello", req, resp)  // https://gitee.com/HW-PLLab/grpc/issues/I62WBX?from=project-issue
            var state:ConState = con.getState()
            // println("state :: > ${state.toString()}")
            @Assert(state.toString(),"IDLE")
            r.close()
        } catch (e1: Exception) {
            println("e1:>> ${e1}")
            returnCode = 1
        }
		println("resp: >> ${resp.toString()}")
        @Assert(resp.toString().contains("Hello >> World") ,true)
        @Assert(returnCode ,0)
    }
    
    @TestCase
    func testDial02():Unit{
        returnCode = 0
        port = ss.port
        registerGreeterServer(server, SubGreeterServer())
		spawn{ =>
			var aa :GrpcError = server.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
        req.name = "World"

        var r:ManualResolver = newBuilderWithScheme("passthrough")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        setDefaultScheme("passthrough")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)
        var dialOption =  ArrayList<DialOption>()
        dialOption.append(withResolvers(r))
		// public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
         try {
            var con:grpc.ClientConn = dial("passthrough:///hello", dialOption) 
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
        port = ss.port
        registerGreeterServer(server, SubGreeterServer())
		spawn{ =>
			var aa :GrpcError = server.serve(lis)
		}
		sleep(1 * 1000 * 1000 * 1000)
        req.name = "World"

        var r:ManualResolver = newBuilderWithScheme("dns")
        register(r)  // public func register(b: Builder): Unit
        var schemeName:String = r.scheme()
        // println("schemeName::> ${schemeName}")
        setDefaultScheme("dns")//设置自定义解析器
        var list = ArrayList<Address>()
        var addr1 = Address()
        addr1.addr = "127.0.0.1:${port}"
        list.append(addr1)
        var s = resolver.State(address: list)
        r.initialState(s)
        var dialOption =  ArrayList<DialOption>()
        dialOption.append(withResolvers(r))
		// public func dial(target: String, opts: ArrayList<DialOption>): ClientConn
         try {
            var con:grpc.ClientConn = dial("dns:///within dns", dialOption) 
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
