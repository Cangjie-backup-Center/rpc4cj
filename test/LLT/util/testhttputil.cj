// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main
public import std.io.*
public import std.fs.*
public import std.time.*
public import compress.zlib.*
public import rpc4cj.grpc.*
public import rpc4cj.transport.*

main (){
    var destFile: File = File("test", CreateOrAppend)
    Array<UInt8>(1024, item: 0)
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
        con.read(buf,Duration.second)
    } catch (e: Exception) {
        succ++
    }
    try {
        con.write(buf,Duration.second)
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
