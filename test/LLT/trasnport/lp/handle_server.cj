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

var port: UInt16 = 0
main (){
    let st: ServerHandlerTransport = ServerHandlerTransport()
    st.getRemoteAddr()
    if (st.isNull()) {
        println(-1)
        return -1
    }

    st.incrMsgSent()
    st.incrMsgRecv()
    try {
        st.drain()
    } catch (e: Exception) {
        return 0
    }

    return 0
}