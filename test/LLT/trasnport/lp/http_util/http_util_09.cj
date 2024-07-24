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
        var addr: SocketAddress = InputStreamConn(ByteArrayStream()).getLocalAddr()
        if (addr.toString().isEmpty()) {
            println(-1)
            return -1
        }
        addr = InputStreamConn(ByteArrayStream()).getRemoteAddr()
        if (addr.toString().isEmpty()) {
            println(-2)
            return -2
        }
    } catch (e: Exception) {
        return 0
    }

    return -1
}