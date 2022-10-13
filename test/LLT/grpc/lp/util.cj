// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import collection.*
from std import time.*
from compress import zlib.*
from std import io.*


main (){
    forceCodec(BaseCodec())
    let creds: PerRPCCredentials = PerRPCCredentialsDemo()
    perRPCCredentials(creds)
    println("true")
}

public class PerRPCCredentialsDemo <: PerRPCCredentials {
    public func getRequestMetadata(uri: ArrayList<String>): (HashMap<String, String>) {
        return HashMap<String, String>()
    }
    public func requireTransportSecurity(): Bool {
        false
    }
}


