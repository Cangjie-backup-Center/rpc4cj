// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*
from net import tls.*
from std import time.*

var port: UInt16 = 0
main (){
    let st: ServerHandlerTransport = ServerHandlerTransport()
    let addr: SocketAddress = st.getRemoteAddr()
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