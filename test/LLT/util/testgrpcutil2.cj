// EXEC: cjc %import-path %L %l %f  %project-path %project-L/protobuf  -l protobuf-cj
// EXEC: ./main

public import rpc4cj.util.*

main (){
    var code = encodeMetadataHeader("str1","str2")
    var str = encodeBinHeader([49,50,51])
    if (str != "MTIz") {
        return 1
    }
    if (code != "str2") {
        return 1
    }
    return 0
}