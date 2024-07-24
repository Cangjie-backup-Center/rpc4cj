// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.grpc.*
public import rpc4cj.transport.*
public import rpc4cj.exceptions.*
public import rpc4cj.util.*
public import std.collection.*

public import rpc4cj.http2.hpack.*
public import rpc4cj.http2.http.*

main (){

    try {
        setRefreshTime(-1)
    } catch (e: Exception) {
        e.printStackTrace()
        return 0
    }

    println("end")

    return -1
}