// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*
public import std.time.*
public import compress.zlib.*
public import std.io.*


main (){
    forceCodec(BaseCodec())
    let creds: PerRPCCredentials = PerRPCCredentialsDemo()
    perRPCCredentials(creds)
    println("true")
}

public class PerRPCCredentialsDemo <: PerRPCCredentials {
    public func getRequestMetadata(_: ArrayList<String>): (HashMap<String, String>) {
        return HashMap<String, String>()
    }
    public func requireTransportSecurity(): Bool {
        false
    }
}


