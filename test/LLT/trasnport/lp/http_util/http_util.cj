// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

from rpc4cj import grpc.*
from rpc4cj import transport.*
from rpc4cj import exceptions.*
from rpc4cj import util.*
from std import io.*
from std import socket.*
from net import tls.*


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