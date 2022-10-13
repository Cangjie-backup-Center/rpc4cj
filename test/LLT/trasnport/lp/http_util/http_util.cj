// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from grpc import grpc.*
from grpc import transport.*
from grpc import exceptions.*
from grpc import util.*
from std import io.*
from std import socket.*
from net import tls.*


main (){
    try {

        let arr: Array<Byte> = Array<Byte>(1024, item: 0)
        let ins = InputStreamConn(ByteArrayStream()).read(arr)
        //ins.close()

        var cfg = TlsClientConfig("")
        TlsConn(TlsSocket(TCP, "127.0.0.1", 0, cfg)).read(arr)
    } catch (e: Exception) {
        println("err")
    }

    return 0
}