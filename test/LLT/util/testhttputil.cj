// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
from std import io.*
from std import fs.*
from std import time.*
from compress import zlib.*
from grpc import grpc.*
from grpc import transport.*

main (){
    var destFile: File = File("test", CreateOrAppend)
    var tempBuf: Array<UInt8> = Array<UInt8>(1024, item: 0)
    var compressOutputStream: CompressOutputStream = CompressOutputStream(destFile)
    var con = GRPCConn.OutputStreamConn(compressOutputStream)
    var buf = Array<Byte>(10, item:0)
    var succ = 0
    try {
        con.read(buf)
    } catch (e: Exception) {
        succ++
    }
    try {
        con.read(buf,Duration.second())
    } catch (e: Exception) {
        succ++
    }
    try {
        con.write(buf,Duration.second())
    } catch (e: Exception) {
        succ++
    }
    try {
        con.getLocalAddr()
    } catch (e: Exception) {
        succ++
    }
    try {
        con.getRemoteAddr()
    } catch (e: Exception) {
        succ++
    }
    try {
        con.close()
    } catch (e: Exception) {
        succ++
    }
    if (succ == 6) {
        return 0
    }
    return 1
}
