// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.io.*
public import std.socket.*
public import net. tls.*


main (){
    try {

        let arr: Array<Byte> = Array<Byte>(1024, item: 0)
        InputStreamConn(ByteArrayStream()).read(arr)
        //ins.close()

        var cfg = TlsClientConfig()
        TlsConn(TlsSocket.client(TcpSocket("127.0.0.1", 0),clientConfig: cfg)).read(arr)
    } catch (e: Exception) {
        println("err")
    }

    return 0
}