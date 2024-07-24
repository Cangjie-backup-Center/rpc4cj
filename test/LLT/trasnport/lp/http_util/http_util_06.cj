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
        let timeout: Duration = Duration.second
        let arr: Array<Byte> = Array<Byte>(1024, item: 0)
        InputStreamConn(ByteArrayStream()).write(arr, timeout)
    } catch (e: Exception) {
        return 0
    }

    return -1
}