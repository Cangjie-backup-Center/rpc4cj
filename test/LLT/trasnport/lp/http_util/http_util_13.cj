// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*
public import net. tls.*
public import std.time.*


main (){
    try {
        var cfg = TlsClientConfig()
        TlsConn(TlsSocket.client(TcpSocket("127.0.0.1", 0),clientConfig: cfg)).getLocalAddr()
    } catch (e: Exception) {
        return 0
    }

    return 0
}