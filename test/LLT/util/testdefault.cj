// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*
public import std.io.*

main (){
    defaultAnyToUnit("test")
    defaultErrorToUnit("test2")
    defaultUInt32ToUnit(UInt32(98))
    defaultUInt64ToUnit(UInt64(123))
    defaultInt64ToUnit(12)
    defaultByteArrayStreamToUnit(ByteArrayStream())
    defaultUnitToUnit()
    var str = contentType("")
    var str2 = contentType("cangjie")
    if(str!="application/grpc") {
        println(str)
        return 1
    }
    if(str2!="application/grpc+cangjie") {
        println(str2)
        return 1
    }
    if(defaultAnyToBool(0)) {
        return 1
    }
    return 0
}